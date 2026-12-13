import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/organ_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../core/widgets/interactive_model_viewer.dart';
import '../../models/organ_model.dart';
import '../../providers/favorites_provider.dart';

class DetailScreen extends StatefulWidget {
  final OrganModel organ;
  final String? initialFocusMesh;

  const DetailScreen({
    super.key,
    required this.organ,
    this.initialFocusMesh,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final InteractiveModelViewerController _viewerController =
      InteractiveModelViewerController();

  late OrganModel _currentOrgan;
  AnatomySelection? _selectedSubPart;
  DissectionState _dissection = const DissectionState();
  String _activeMeshName = '';

  @override
  void initState() {
    super.initState();
    _currentOrgan = widget.organ;
    if (widget.initialFocusMesh != null && widget.initialFocusMesh!.isNotEmpty) {
      _activeMeshName = widget.initialFocusMesh!;
    } else if (_currentOrgan.meshNodeNames.isNotEmpty) {
      _activeMeshName = _currentOrgan.meshNodeNames.first;
    }
  }

  void _onAnatomyPicked(AnatomySelection selection) {
    setState(() {
      _selectedSubPart = selection;
      _activeMeshName = selection.meshName;
    });
    if (selection.fromLabel && mounted) {
      showAnatomyQuickInfoSheet(
        context,
        meshName: selection.meshName,
        nameTr: selection.nameTr,
        nameLatin: selection.nameLatin,
        systemId: selection.systemId,
        onFocus3D: () => _viewerController.focusOnMesh(selection.meshName),
        onIsolate3D: () => _viewerController.isolateSelected(),
      );
    }
  }

  void _focusOnMesh(String meshName) {
    setState(() {
      _activeMeshName = meshName;
      final term = AnatomyTerms.lookup(meshName);
      if (term != null) {
        _selectedSubPart = AnatomySelection(
          meshName: meshName,
          nameTr: term.tr,
          nameLatin: term.la,
          systemNameTr: _currentOrgan.systemNameTr,
          systemNameLatin: _currentOrgan.systemNameLatin,
          systemId: _currentOrgan.systemId,
        );
      }
    });
    _viewerController.focusOnMesh(meshName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isFav = favoritesProvider.isFavorite(_currentOrgan);

    final sys = OrganData.systemFor(_currentOrgan.systemId);
    final modelPath = _currentOrgan.glbModelPathMale.isNotEmpty
        ? _currentOrgan.glbModelPathMale
        : (sys.glbModelPathsMale.isNotEmpty ? sys.glbModelPathsMale.first : '');

    final displayNameTr = _selectedSubPart?.nameTr ?? _currentOrgan.nameTr;
    final displayNameLa = _selectedSubPart?.nameLatin ?? _currentOrgan.nameLatin;
    final displayMesh = _selectedSubPart?.meshName ??
        (_activeMeshName.isNotEmpty ? _activeMeshName : _currentOrgan.nameEn);

    final note = AnatomyStudyNotes.forStructure(
      meshName: displayMesh,
      nameTr: displayNameTr,
      nameLatin: displayNameLa,
      systemId: _selectedSubPart?.systemId ?? _currentOrgan.systemId,
      customDescriptionTr:
          _selectedSubPart == null ? _currentOrgan.descriptionTr : null,
      customClinicalTr:
          _selectedSubPart == null ? _currentOrgan.clinicalNotesTr : null,
    );

    final vesselBadge = note.vesselKind == 'artery'
        ? ('Atardamar • Arteria', const Color(0xFFE53935))
        : note.vesselKind == 'vein'
            ? ('Toplardamar • Vena', const Color(0xFF1E88E5))
            : note.vesselKind == 'heart'
                ? ('Kalp • Cor', const Color(0xFFAD1457))
                : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayNameTr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              displayNameLa,
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Kamerayı Sıfırla',
            onPressed: () => _viewerController.resetCamera(),
          ),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : null,
            ),
            onPressed: () => favoritesProvider.toggleFavorite(_currentOrgan),
          ),
        ],
      ),
      body: Column(
        children: [
          // ÜST YARI: 3D GÖRÜNTÜLEYİCİ + HIZLI DİSEKSİYON ÇUBUĞU
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                InteractiveModelViewer(
                  key: ValueKey('detail_viewer_${_currentOrgan.id}_$_activeMeshName'),
                  modelPath: modelPath,
                  controller: _viewerController,
                  initialFocusMesh: _activeMeshName,
                  onAnatomySelected: _onAnatomyPicked,
                  onDissectionChanged: (st) {
                    if (mounted) setState(() => _dissection = st);
                  },
                  onPartDeselected: () {
                    setState(() => _selectedSubPart = null);
                  },
                ),
                // Sağ üst hızlı diseksiyon butonları
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22).withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _miniAction(
                          Icons.filter_center_focus,
                          'İzole Et',
                          _dissection.isolated,
                          () => _viewerController.isolateSelected(),
                        ),
                        _miniAction(
                          Icons.blur_circular,
                          'Komşuluğu Gör (Soluklaştır)',
                          _dissection.faded,
                          () => _viewerController.setFadeOthers(!_dissection.faded),
                        ),
                        _miniAction(
                          Icons.visibility_off_outlined,
                          'Gizle',
                          false,
                          () => _viewerController.hideSelected(),
                        ),
                        _miniAction(
                          Icons.push_pin_outlined,
                          '3D Pin',
                          _dissection.pinCount > 0,
                          () => _viewerController.togglePinSelected(),
                        ),
                        _miniAction(
                          Icons.restore,
                          'Tümünü Göster',
                          false,
                          () {
                            _viewerController.restoreAll();
                            _viewerController.clearPins();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ALT YARI: YAPILANDIRILMIŞ TÜRKÇE ANATOMİ DERS KARTI
          Expanded(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0E1219) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                children: [
                  // Sistem & Damar Türü Rozetleri
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: sys.accentColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${sys.nameTr} • ${sys.nameLatin}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : sys.accentColor,
                          ),
                        ),
                      ),
                      if (vesselBadge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: vesselBadge.$2.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: vesselBadge.$2.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            vesselBadge.$1,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : vesselBadge.$2,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Türkçe + Latince TA2 Başlık (Latince isme tıklayınca hızlı bilgi + kök çözümleyici açılır)
                  Text(
                    displayNameTr,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ClickableLatinBadge(
                      nameLatin: displayNameLa,
                      fontSize: 13.5,
                      onTap: () => showAnatomyQuickInfoSheet(
                        context,
                        meshName: displayMesh,
                        nameTr: displayNameTr,
                        nameLatin: displayNameLa,
                        systemId:
                            _selectedSubPart?.systemId ?? _currentOrgan.systemId,
                        customDescriptionTr: _selectedSubPart == null
                            ? _currentOrgan.descriptionTr
                            : null,
                        customClinicalTr: _selectedSubPart == null
                            ? _currentOrgan.clinicalNotesTr
                            : null,
                        onFocus3D: () => _viewerController.focusOnMesh(displayMesh),
                        onIsolate3D: () => _viewerController.isolateSelected(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 1. Anatomik Tanım & Topografi
                  _buildLessonCard(
                    context,
                    icon: Icons.info_outline,
                    title: 'Anatomik Tanım ve Konum (Topografi)',
                    body: note.summaryTr,
                    accent: theme.primaryColor,
                  ),
                  const SizedBox(height: 10),

                  // 2. Fizyolojik Görev
                  _buildLessonCard(
                    context,
                    icon: Icons.bolt_outlined,
                    title: 'Fizyolojik Görev ve Fonksiyon',
                    body: note.functionTr,
                    accent: const Color(0xFF00897B),
                  ),
                  const SizedBox(height: 10),

                  // 3. Köken / Origo & Dallar / İnsersiyo
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildLessonCard(
                          context,
                          icon: Icons.call_split,
                          title: note.originLabel,
                          body: note.originValueTr,
                          accent: const Color(0xFF1E88E5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildLessonCard(
                          context,
                          icon: Icons.account_tree_outlined,
                          title: note.insertionLabel,
                          body: note.insertionValueTr,
                          accent: const Color(0xFF8E24AA),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 4. Kanlanma & İnnervasyon
                  _buildLessonCard(
                    context,
                    icon: Icons.hub_outlined,
                    title: 'Kanlanma, İnnervasyon ve Komşuluk',
                    body: note.vascularAndNerveTr,
                    accent: const Color(0xFFE53935),
                  ),
                  const SizedBox(height: 10),

                  // 5. Klinik Korelasyon & Ders İpuçları
                  _buildLessonCard(
                    context,
                    icon: Icons.local_hospital_outlined,
                    title: 'Klinik Korelasyon & Sınav İpuçları',
                    body: note.clinicalNotesTr,
                    accent: const Color(0xFFEF6C00),
                    highlighted: true,
                  ),

                  // 6. Tıklanabilir Alt Yapılar
                  if (_currentOrgan.meshNodeNames.length > 1) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.layers, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'İlişkili 3D Alt Yapılar (${_currentOrgan.meshNodeNames.length})',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _currentOrgan.meshNodeNames.map((node) {
                        final term = AnatomyTerms.lookup(node);
                        final label = term != null ? '${term.tr} (${term.la})' : node;
                        final isFocused = _activeMeshName == node;
                        return ActionChip(
                          avatar: Icon(
                            Icons.zoom_in,
                            size: 14,
                            color: isFocused ? Colors.white : theme.primaryColor,
                          ),
                          backgroundColor: isFocused
                              ? theme.primaryColor
                              : theme.primaryColor.withValues(alpha: 0.1),
                          label: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              color: isFocused ? Colors.white : null,
                            ),
                          ),
                          onPressed: () => _focusOnMesh(node),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniAction(
    IconData icon,
    String tooltip,
    bool active,
    VoidCallback onTap,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF2BF5A5).withValues(alpha: 0.25)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 17,
            color: active ? const Color(0xFF2BF5A5) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildLessonCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
    required Color accent,
    bool highlighted = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlighted
            ? accent.withValues(alpha: isDark ? 0.14 : 0.08)
            : (isDark
                ? const Color(0xFF161B22)
                : const Color(0xFFF6F8FB)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? accent.withValues(alpha: 0.45)
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
