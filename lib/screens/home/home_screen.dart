import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/organ_data.dart';
import '../../core/data/regional_and_clinical_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../core/widgets/interactive_model_viewer.dart';
import '../../core/widgets/latin_glossary_sheet.dart';
import '../../models/organ_model.dart';
import '../../providers/study_progress_provider.dart';
import '../details/detail_screen.dart';
import '../quiz/anatomy_quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final InteractiveModelViewerController _viewerController =
      InteractiveModelViewerController();

  static bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  late final Map<String, bool> _systemVisibility = {
    SystemIds.skeletal: true,
    SystemIds.joints: false,
    SystemIds.muscular: false,
    SystemIds.cardiovascular: true,
    SystemIds.lymphatic: false,
    SystemIds.nervous: false,
    SystemIds.respiratory: false,
    SystemIds.digestive: false,
    SystemIds.urogenital: false,
    // Mobilde şeffaf X-Ray deri açılışta kapalı başlar (GPU overdraw tasarrufu; tek dokunuşla açılabilir)
    SystemIds.integumentary: !_isMobilePlatform,
  };

  final Map<String, double> _systemOpacity = {
    SystemIds.skeletal: 1.0,
    SystemIds.joints: 1.0,
    SystemIds.muscular: 1.0,
    SystemIds.cardiovascular: 1.0,
    SystemIds.lymphatic: 1.0,
    SystemIds.nervous: 1.0,
    SystemIds.respiratory: 1.0,
    SystemIds.digestive: 1.0,
    SystemIds.urogenital: 1.0,
    SystemIds.integumentary: 0.16,
  };

  late final Set<String> _loadedSystems = {
    SystemIds.skeletal,
    SystemIds.cardiovascular,
    if (!_isMobilePlatform) SystemIds.integumentary,
  };

  String _opacityTargetSystem = SystemIds.integumentary;
  String _vesselFilter = 'all'; // 'all' | 'arteries' | 'veins' | 'heart'

  // Anatomical planes & clipping state
  bool _showPlaneControls = false;
  final Map<String, bool> _planeVisible = {
    'sagittal': false,
    'coronal': false,
    'transverse': false,
  };
  bool _planeClipEnabled = false;
  double _planeOffset = 0.0;
  String _activePlane = 'sagittal';

  AnatomySelection? _selectedAnatomy;
  OrganModel? _matchedOrgan;
  DissectionState _dissection = const DissectionState();
  bool _isLoading = true;
  String _loadingLabel = 'İskelet & Damar Sistemi';
  bool _layersExpanded = true;
  bool _autoLabels = true;
  ClinicalCase? _activeClinicalCase;

  List<ViewerLayerConfig> _buildInitialLayers() {
    return OrganData.systems.map((sys) {
      return ViewerLayerConfig(
        systemId: sys.id,
        modelAssetPaths: sys.glbModelPathsMale,
        visible: _systemVisibility[sys.id] ?? false,
        opacity: _systemOpacity[sys.id] ?? sys.defaultOpacity,
        ghost: sys.xrayByDefault,
      );
    }).toList();
  }

  void _onAnatomyPicked(AnatomySelection selection) {
    final normalized = AnatomyTerms.normalize(selection.meshName);
    final sys = OrganData.systemFor(selection.systemId);
    final note = AnatomyStudyNotes.forStructure(
      meshName: selection.meshName,
      nameTr: selection.nameTr,
      nameLatin: selection.nameLatin,
      systemId: selection.systemId,
    );

    try {
      context.read<StudyProgressProvider>().recordStructureViewed(
            meshKey: selection.meshName,
            nameTr: selection.nameTr,
            nameLatin: selection.nameLatin,
            systemId: selection.systemId,
          );
    } catch (_) {}

    setState(() {
      _selectedAnatomy = selection;
      _matchedOrgan = OrganData.organs.firstWhere(
        (o) =>
            o.meshNodeNames.any((m) => AnatomyTerms.normalize(m) == normalized) ||
            o.nameLatin.toLowerCase() == selection.nameLatin.toLowerCase(),
        orElse: () => OrganModel(
          id: normalized,
          nameTr: selection.nameTr,
          nameLatin: selection.nameLatin,
          nameEn: selection.meshName,
          systemId: selection.systemId,
          systemNameTr: selection.systemNameTr,
          systemNameLatin: selection.systemNameLatin,
          glbModelPathMale: sys.glbModelPathsMale.first,
          glbModelPathFemale: sys.glbModelPathsMale.first,
          meshNodeNames: [selection.meshName],
          descriptionTr: note.summaryTr,
          clinicalNotesTr: note.clinicalNotesTr,
        ),
      );
    });

    // Eğer kullanıcı doğrudan 3D üzerindeki Latince/Türkçe etikete tıkladıysa
    // anında Görev & Özellikler penceresini aç!
    if (selection.fromLabel && mounted) {
      _openQuickInfoForSelection(selection, _matchedOrgan);
    }
  }

  void _openQuickInfoForSelection(AnatomySelection sel, OrganModel? organ) {
    showAnatomyQuickInfoSheet(
      context,
      meshName: sel.meshName,
      nameTr: sel.nameTr,
      nameLatin: sel.nameLatin,
      systemId: sel.systemId,
      onFocus3D: () => _viewerController.focusOnMesh(sel.meshName),
      onIsolate3D: () => _viewerController.isolateSelected(),
      onOpenFullDetail: organ == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(
                    organ: organ,
                    initialFocusMesh: sel.meshName,
                  ),
                ),
              );
            },
    );
  }

  Future<void> _ensureSystemsActive(List<String> systemIds) async {
    bool newlyLoading = false;
    for (final sys in OrganData.systems) {
      final shouldShow = systemIds.contains(sys.id) || sys.id == SystemIds.integumentary;
      final currentlyVisible = _systemVisibility[sys.id] ?? false;
      if (shouldShow && !_loadedSystems.contains(sys.id)) {
        newlyLoading = true;
        _loadedSystems.add(sys.id);
        setState(() => _systemVisibility[sys.id] = true);
        await _viewerController.loadLayerIfNeeded(
          ViewerLayerConfig(
            systemId: sys.id,
            modelAssetPaths: sys.glbModelPathsMale,
            visible: true,
            opacity: _systemOpacity[sys.id] ?? sys.defaultOpacity,
            ghost: sys.xrayByDefault,
          ),
        );
      } else if (shouldShow != currentlyVisible) {
        setState(() => _systemVisibility[sys.id] = shouldShow);
        if (_loadedSystems.contains(sys.id)) {
          await _viewerController.toggleSystemLayer(sys.id, shouldShow);
        }
      }
    }
    if (newlyLoading) {
      await Future.delayed(const Duration(milliseconds: 900));
    }
  }

  Future<void> _applyRegionalPreset(RegionalPreset preset) async {
    setState(() => _activeClinicalCase = null);
    await _viewerController.restoreAll();
    await _ensureSystemsActive(preset.systems);
    await _viewerController.focusOnMesh(preset.focusMesh);
  }

  Future<void> _applyClinicalCase(ClinicalCase c) async {
    setState(() => _activeClinicalCase = c);
    await _viewerController.restoreAll();
    await _ensureSystemsActive(c.systems);
    await _viewerController.focusClinicalCase(c.relatedMeshes, fadeOthers: true);
  }

  void _showRegionsAndCasesSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.45,
          maxChildSize: 0.94,
          builder: (_, scrollCtrl) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111621) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                ),
              ),
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.explore_outlined,
                          color: Color(0xFF2BF5A5), size: 22),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Bölgesel Odak & Klinik Vakalar',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'BÖLGESEL ANATOMİ ÖN AYARLARI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: RegionalAndClinicalData.regionalPresets.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 2.1,
                    ),
                    itemBuilder: (_, idx) {
                      final p = RegionalAndClinicalData.regionalPresets[idx];
                      return InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _applyRegionalPreset(p);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF171E2C)
                                : const Color(0xFFF4F7FB),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: const Color(0xFF2BF5A5).withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                p.titleTr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                p.titleLatin,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontStyle: FontStyle.italic,
                                  color: Color(0xFF2BF5A5),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'KLİNİK VAKA SENARYOLARI (${RegionalAndClinicalData.clinicalCases.length})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...RegionalAndClinicalData.clinicalCases.map((c) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _applyClinicalCase(c);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.titleTr,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF6C00)
                                          .withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      c.specialtyTr,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFEF6C00),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                c.titleLatin,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  color: Color(0xFF2BF5A5),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                c.summaryTr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _clearSelection() {
    setState(() {
      _selectedAnatomy = null;
      _matchedOrgan = null;
    });
    _viewerController.clearSelection();
  }

  Future<void> _toggleLayer(String systemId) async {
    final nextVisible = !(_systemVisibility[systemId] ?? false);
    setState(() {
      _systemVisibility[systemId] = nextVisible;
      if (nextVisible) _opacityTargetSystem = systemId;
    });

    if (nextVisible && !_loadedSystems.contains(systemId)) {
      _loadedSystems.add(systemId);
      final sys = OrganData.systemFor(systemId);
      await _viewerController.loadLayerIfNeeded(
        ViewerLayerConfig(
          systemId: sys.id,
          modelAssetPaths: sys.glbModelPathsMale,
          visible: true,
          opacity: _systemOpacity[systemId] ?? sys.defaultOpacity,
          ghost: sys.xrayByDefault,
        ),
      );
    } else {
      await _viewerController.toggleSystemLayer(systemId, nextVisible);
    }
  }

  void _setOpacity(String systemId, double value) {
    setState(() => _systemOpacity[systemId] = value);
    _viewerController.setSystemOpacity(systemId, value);
  }

  void _setVesselFilter(String mode) {
    setState(() => _vesselFilter = mode);
    _viewerController.setVesselFilter(mode);
  }

  void _updatePlane(String plane, {bool? visible, bool? clip, double? offset}) {
    setState(() {
      _activePlane = plane;
      if (visible != null) _planeVisible[plane] = visible;
      if (clip != null) _planeClipEnabled = clip;
      if (offset != null) _planeOffset = offset;
    });
    _viewerController.setAnatomicalPlane(
      plane,
      _planeVisible[plane] ?? false,
      clip: _planeClipEnabled,
      offset: _planeOffset,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSelection = _selectedAnatomy != null;
    final mq = MediaQuery.of(context);
    final isCompact = mq.size.width < 620;
    final showVesselFilter = _systemVisibility[SystemIds.cardiovascular] == true;
    final belowHudTop = mq.padding.top + (isCompact && showVesselFilter ? 114.0 : 72.0);

    final vesselFilterWidget = _buildGlassContainer(
      padding: const EdgeInsets.all(4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildVesselChip('all', 'Tümü', Colors.teal),
            _buildVesselChip('arteries', 'Arter', const Color(0xFFE53935)),
            _buildVesselChip('veins', 'Ven', const Color(0xFF1E88E5)),
            _buildVesselChip('heart', 'Kalp', const Color(0xFFAD1457)),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0E1219) : const Color(0xFFF3F6FA),
      body: Stack(
        children: [
          // 1. TAM EKRAN 3D TEK KOORDİNATLI Z-ANATOMY SAHNESİ
          Positioned.fill(
            child: InteractiveModelViewer(
              key: const ValueKey('home_atlas_unified_z_anatomy'),
              controller: _viewerController,
              initialLayers: _buildInitialLayers(),
              onAnatomySelected: _onAnatomyPicked,
              onPartDeselected: () {
                setState(() {
                  _selectedAnatomy = null;
                  _matchedOrgan = null;
                });
              },
              onDissectionChanged: (st) {
                if (mounted) setState(() => _dissection = st);
              },
              onLoadingSystemChanged: (label) {
                if (mounted) {
                  setState(() {
                    _loadingLabel = label;
                    _isLoading = label.isNotEmpty;
                  });
                }
              },
              onLoaded: () {
                if (mounted) setState(() => _isLoading = false);
              },
            ),
          ),

          // 2. ÜST HUD: BAŞLIK + DOLAŞIM FİLTRESİ + KAMERA SIFIRLA (Responsive: Mobil'de taşma yapmaz)
          Positioned(
            top: mq.padding.top + 10,
            left: 14,
            right: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: _buildGlassContainer(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 7),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                AppAssets.appIcon,
                                width: 28,
                                height: 28,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'İNSAN ATLASI 3D',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  Text(
                                    'Terminologia Anatomica • 2.903 Yapı',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontStyle: FontStyle.italic,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isCompact && showVesselFilter) ...[
                      vesselFilterWidget,
                      const SizedBox(width: 8),
                    ],
                    _buildGlassContainer(
                      padding: EdgeInsets.zero,
                      child: IconButton(
                        icon: const Icon(Icons.center_focus_strong, size: 20),
                        tooltip: 'Kamerayı Sıfırla',
                        onPressed: () => _viewerController.resetCamera(),
                      ),
                    ),
                  ],
                ),
                if (isCompact && showVesselFilter) ...[
                  const SizedBox(height: 8),
                  vesselFilterWidget,
                ],
              ],
            ),
          ),

          // 3. YÜKLEME GÖSTERGESİ
          if (_isLoading)
            Positioned(
              top: belowHudTop,
              left: 14,
              right: 68,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _buildGlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF2BF5A5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _loadingLabel.isEmpty
                              ? '3D Sistem Yükleniyor...'
                              : 'Yükleniyor: $_loadingLabel...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 3B. AKTİF KLİNİK VAKA BANNERI
          if (_activeClinicalCase != null)
            Positioned(
              top: belowHudTop,
              left: 14,
              right: 68,
              child: _buildActiveClinicalCaseCard(context, _activeClinicalCase!),
            ),

          // 4. SOL ALT: 10 SİSTEMLİ KATMAN KONTROL PANELİ
          Positioned(
            left: 14,
            bottom: hasSelection ? 215 : 18,
            child: _buildLayerControlPanel(context),
          ),

          // 5. SAĞ TARAF: 3D DİSEKSİYON & ANATOMİK DÜZLEM ARAÇ ÇUBUĞU
          Positioned(
            right: 14,
            top: mq.padding.top + 72,
            bottom: hasSelection ? 215 : 18,
            child: Align(
              alignment: Alignment.topRight,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDissectionToolbar(context, hasSelection),
                    if (_showPlaneControls) ...[
                      const SizedBox(height: 8),
                      _buildAnatomicalPlanesPanel(context),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 6. ALT CANLI TÜRKÇE + LATİNCE DERS BİLGİ KARTI
          if (hasSelection)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: _buildLiveTerminologyCard(context),
            ),
        ],
      ),
    );
  }

  Widget _buildVesselChip(String mode, String label, Color color) {
    final active = _vesselFilter == mode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _setVesselFilter(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.w600,
            color: active ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildDissectionToolbar(BuildContext context, bool hasSelection) {
    return _buildGlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToolButton(
            icon: Icons.visibility_off_outlined,
            tooltip: 'Seçili Yapıyı Gizle (Diseksiyon)',
            enabled: hasSelection,
            onTap: () => _viewerController.hideSelected(),
          ),
          _buildToolButton(
            icon: Icons.filter_center_focus,
            tooltip: 'Seçili Yapıyı İzole Et',
            enabled: hasSelection,
            active: _dissection.isolated,
            onTap: () => _viewerController.isolateSelected(),
          ),
          _buildToolButton(
            icon: Icons.blur_circular,
            tooltip: 'Komşuluğu Gör (Diğerlerini Soluklaştır)',
            enabled: hasSelection,
            active: _dissection.faded,
            onTap: () => _viewerController.setFadeOthers(!_dissection.faded),
          ),
          _buildToolButton(
            icon: Icons.push_pin_outlined,
            tooltip: '3D Türkçe/Latince Pin Sabitle',
            enabled: hasSelection,
            active: _dissection.pinCount > 0,
            badge: _dissection.pinCount > 0 ? '${_dissection.pinCount}' : null,
            onTap: () => _viewerController.togglePinSelected(),
          ),
          const SizedBox(height: 4),
          Container(height: 1, width: 28, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 4),
          _buildToolButton(
            icon: Icons.medical_services_outlined,
            tooltip: 'Bölgesel Odak & Klinik Vakalar',
            enabled: true,
            active: _activeClinicalCase != null,
            onTap: _showRegionsAndCasesSheet,
          ),
          _buildToolButton(
            icon: Icons.translate,
            tooltip: 'Latince Anatomi Sözlüğü',
            enabled: true,
            onTap: () => showLatinGlossarySheet(context),
          ),
          _buildToolButton(
            icon: Icons.quiz_outlined,
            tooltip: '3D Anatomi Sınav & Flashcard',
            enabled: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnatomyQuizScreen()),
              );
            },
          ),
          _buildToolButton(
            icon: Icons.label_outline,
            tooltip: 'Görünen Ana Yapı Etiketleri (Oto)',
            enabled: true,
            active: _autoLabels,
            onTap: () {
              setState(() => _autoLabels = !_autoLabels);
              _viewerController.setAutoLabels(_autoLabels);
            },
          ),
          _buildToolButton(
            icon: Icons.grid_on_rounded,
            tooltip: 'Anatomik Düzlemler & Kesit (Sagittal/Koronal/Transvers)',
            enabled: true,
            active: _showPlaneControls || _planeVisible.values.any((v) => v),
            onTap: () => setState(() => _showPlaneControls = !_showPlaneControls),
          ),
          _buildToolButton(
            icon: Icons.undo,
            tooltip: 'Son Diseksiyonu Geri Al',
            enabled: _dissection.canUndo || _dissection.isolated,
            onTap: () => _viewerController.undoDissection(),
          ),
          _buildToolButton(
            icon: Icons.restore,
            tooltip: 'Tüm Yapıları & Pinleri Geri Getir',
            enabled: _dissection.hiddenCount > 0 ||
                _dissection.isolated ||
                _dissection.faded ||
                _dissection.pinCount > 0,
            onTap: () {
              _viewerController.restoreAll();
              _viewerController.clearPins();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    bool active = false,
    String? badge,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = const Color(0xFF2BF5A5);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          width: 38,
          height: 36,
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: isDark ? 0.25 : 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active ? Border.all(color: activeColor, width: 1.2) : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: !enabled
                    ? Colors.grey.withValues(alpha: 0.4)
                    : active
                        ? (isDark ? activeColor : const Color(0xFF00796B))
                        : (isDark ? Colors.white : Colors.black87),
              ),
              if (badge != null)
                Positioned(
                  right: 3,
                  top: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnatomicalPlanesPanel(BuildContext context) {
    final planes = [
      ('sagittal', 'Sagittal', 'Planum sagittale', const Color(0xFF38BDF8)),
      ('coronal', 'Koronal', 'Planum coronale', const Color(0xFFFBBF24)),
      ('transverse', 'Transvers', 'Planum transversum', const Color(0xFF34D399)),
    ];

    return _buildGlassContainer(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: 210,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.layers_clear_outlined, size: 15),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'ANATOMİK DÜZLEMLER',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _showPlaneControls = false),
                  child: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...planes.map((p) {
              final visible = _planeVisible[p.$1] ?? false;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: InkWell(
                  onTap: () => _updatePlane(p.$1, visible: !visible),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: visible ? p.$4.withValues(alpha: 0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: visible ? p.$4 : Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          visible ? Icons.check_box : Icons.check_box_outline_blank,
                          size: 15,
                          color: visible ? p.$4 : Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.$2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            Text(p.$3, style: const TextStyle(fontSize: 9, fontStyle: FontStyle.italic)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Gerçek Zamanlı Kesit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                Switch(
                  value: _planeClipEnabled,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (val) => _updatePlane(_activePlane, clip: val),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Düzlem Konumu', style: TextStyle(fontSize: 10)),
                Text('${(_planeOffset * 100).round()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: _planeOffset,
                min: -1.0,
                max: 1.0,
                onChanged: (val) => _updatePlane(_activePlane, offset: val),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayerControlPanel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final systems = [
      (SystemIds.skeletal, 'İskelet', isDark ? const Color(0xFFE6CE9C) : const Color(0xFF6D4C41)),
      (SystemIds.joints, 'Eklemler', isDark ? const Color(0xFFB0BEC5) : const Color(0xFF455A64)),
      (SystemIds.muscular, 'Kas', const Color(0xFFD81B60)),
      (SystemIds.cardiovascular, 'Damarlar', const Color(0xFFE53935)),
      (SystemIds.nervous, 'Sinir', isDark ? const Color(0xFFFFD54F) : const Color(0xFFF57F17)),
      (SystemIds.respiratory, 'Solunum', const Color(0xFF1E88E5)),
      (SystemIds.digestive, 'Sindirim', const Color(0xFFE65100)),
      (SystemIds.urogenital, 'Üriner/Üreme', const Color(0xFF5E35B1)),
      (SystemIds.lymphatic, 'Lenfatik', const Color(0xFF00897B)),
      (SystemIds.integumentary, 'Deri (X-Ray)', const Color(0xFF00ACC1)),
    ];

    final targetName = AnatomyTerms.systemNameTr(_opacityTargetSystem);
    final targetOpacity = _systemOpacity[_opacityTargetSystem] ?? 1.0;

    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final panelMaxW = (screenW - 88).clamp(170.0, 224.0);

    return _buildGlassContainer(
      padding: const EdgeInsets.all(10),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: panelMaxW,
          maxHeight: screenH * 0.44,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
            InkWell(
              onTap: () => setState(() => _layersExpanded = !_layersExpanded),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.layers_outlined, size: 15),
                  const SizedBox(width: 6),
                  Text(
                    'SİSTEM KATMANLARI',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.6,
                        ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _layersExpanded ? Icons.expand_more : Icons.expand_less,
                    size: 16,
                  ),
                ],
              ),
            ),
            if (_layersExpanded) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: systems.map((sys) {
                  final id = sys.$1;
                  final name = sys.$2;
                  final color = sys.$3;
                  final isVisible = _systemVisibility[id] ?? false;

                  return InkWell(
                    onTap: () => _toggleLayer(id),
                    onLongPress: () => setState(() => _opacityTargetSystem = id),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: isVisible
                            ? color.withValues(alpha: isDark ? 0.28 : 0.16)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.04)),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isVisible ? color : Colors.grey.withValues(alpha: 0.35),
                          width: isVisible ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isVisible ? Icons.check_circle : Icons.circle_outlined,
                            size: 13,
                            color: isVisible ? color : Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isVisible ? FontWeight.bold : FontWeight.w500,
                              color: isVisible
                                  ? (isDark ? Colors.white : color)
                                  : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.withValues(alpha: 0.22)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$targetName Opaklık',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '%${(targetOpacity * 100).round()}',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 24,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2.5,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: targetOpacity,
                          min: 0.05,
                          max: 1.0,
                          onChanged: (val) => _setOpacity(_opacityTargetSystem, val),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveTerminologyCard(BuildContext context) {
    final sel = _selectedAnatomy!;
    final organ = _matchedOrgan;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final note = AnatomyStudyNotes.forStructure(
      meshName: sel.meshName,
      nameTr: sel.nameTr,
      nameLatin: sel.nameLatin,
      systemId: sel.systemId,
      customDescriptionTr: organ?.descriptionTr,
      customClinicalTr: organ?.clinicalNotesTr,
    );

    final vesselBadge = note.vesselKind == 'artery'
        ? ('Atardamar • Arteria', const Color(0xFFE53935))
        : note.vesselKind == 'vein'
            ? ('Toplardamar • Vena', const Color(0xFF1E88E5))
            : note.vesselKind == 'heart'
                ? ('Kalp • Cor', const Color(0xFFAD1457))
                : null;

    return _buildGlassContainer(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${sel.systemNameTr} • ${sel.systemNameLatin}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xFF2BF5A5) : theme.primaryColor,
                            ),
                          ),
                        ),
                        if (vesselBadge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: vesselBadge.$2.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: vesselBadge.$2.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              vesselBadge.$1,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : vesselBadge.$2,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _openQuickInfoForSelection(sel, organ),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          sel.nameTr,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClickableLatinBadge(
                      nameLatin: sel.nameLatin,
                      fontSize: 12,
                      onTap: () => _openQuickInfoForSelection(sel, organ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 19),
                onPressed: _clearSelection,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            note.functionTr,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openQuickInfoForSelection(sel, organ),
                  icon: const Icon(Icons.auto_stories_outlined, size: 16),
                  label: const Text('Özellik & Görev Penceresi', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _viewerController.focusOnMesh(sel.meshName),
                icon: const Icon(Icons.zoom_in, size: 16),
                label: const Text('Odakla', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveClinicalCaseCard(BuildContext context, ClinicalCase c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _buildGlassContainer(
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.local_hospital, size: 15, color: Color(0xFFEF6C00)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${c.titleTr} • ${c.specialtyTr}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() => _activeClinicalCase = null);
                  _viewerController.restoreAll();
                },
                child: const Icon(Icons.close, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            c.mechanismTr,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: c.relatedMeshes.map((meshKey) {
                final term = AnatomyTerms.resolve(meshKey);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      _viewerController.focusOnMesh(meshKey);
                      showAnatomyQuickInfoSheet(
                        context,
                        meshName: meshKey,
                        nameTr: term.tr,
                        nameLatin: term.la,
                        systemId: term.systemId,
                        onFocus3D: () => _viewerController.focusOnMesh(meshKey),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2BF5A5).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF2BF5A5).withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        '${term.tr} (${term.la})',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child, EdgeInsetsGeometry? padding}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF161B22)
                .withValues(alpha: _isMobilePlatform ? 0.90 : 0.80)
            : Colors.white.withValues(alpha: _isMobilePlatform ? 0.94 : 0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.black.withValues(alpha: 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: _isMobilePlatform ? 8 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );

    // Android/iOS'ta canlı WebView PlatformView üzerinde çoklu BackdropFilter
    // her karede GPU readback + bulanıklaştırma zorlayıp FPS'i ciddi düşürür.
    if (_isMobilePlatform) {
      return ClipRRect(borderRadius: BorderRadius.circular(14), child: box);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: box,
      ),
    );
  }
}
