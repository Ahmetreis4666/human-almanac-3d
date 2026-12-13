import 'package:flutter/material.dart';

import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/organ_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../core/widgets/interactive_model_viewer.dart';
import '../../models/organ_model.dart';
import '../details/detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final List<AnatomySystemModel> _systems = OrganData.systems;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anatomik Sistemler',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Systemata Corporis Humani (TA2) • 10 Uyumlu 3D Sistem',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: _systems.length,
        itemBuilder: (context, index) {
          final system = _systems[index];
          final meshCount = AnatomyTerms.meshCountForSystem(system.id);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: isDark ? 2 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: system.accentColor.withValues(alpha: 0.4),
                width: 1.2,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SystemDetailView(system: system),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: system.accentColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: system.accentColor.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        _getSystemIcon(system.id),
                        color: system.accentColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            system.nameTr,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            system.nameLatin,
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color:
                                      system.accentColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$meshCount Tıklanabilir 3D Yapı',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : system.accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.view_in_ar,
                                  size: 13, color: theme.primaryColor),
                              const SizedBox(width: 4),
                              Text(
                                '3D Model',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 15),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getSystemIcon(String systemId) {
    switch (systemId) {
      case SystemIds.skeletal:
        return Icons.accessibility_new;
      case SystemIds.joints:
        return Icons.hub;
      case SystemIds.muscular:
        return Icons.fitness_center;
      case SystemIds.cardiovascular:
        return Icons.favorite;
      case SystemIds.nervous:
        return Icons.psychology;
      case SystemIds.respiratory:
        return Icons.air;
      case SystemIds.digestive:
        return Icons.restaurant;
      case SystemIds.urogenital:
        return Icons.water_drop;
      case SystemIds.lymphatic:
        return Icons.shield;
      case SystemIds.integumentary:
        return Icons.fingerprint;
      default:
        return Icons.category;
    }
  }
}

/// Dedicated 3D system classroom view: full 3D system + dissection controls
/// on top, searchable Turkish + Latin TA2 list of EVERY structure (incl. all
/// 673 vessels in Cardiovascular) below.
class SystemDetailView extends StatefulWidget {
  final AnatomySystemModel system;

  const SystemDetailView({super.key, required this.system});

  @override
  State<SystemDetailView> createState() => _SystemDetailViewState();
}

class _SystemDetailViewState extends State<SystemDetailView> {
  final InteractiveModelViewerController _viewerController =
      InteractiveModelViewerController();
  late final List<MapEntry<String, AnatomicalTerm>> _allStructures;

  String _searchQuery = '';
  String _vesselFilter = 'all'; // 'all' | 'arteries' | 'veins' | 'heart'
  String _selectedMeshName = '';
  AnatomySelection? _selection;
  DissectionState _dissection = const DissectionState();

  @override
  void initState() {
    super.initState();
    _allStructures = AnatomyTerms.structuresForSystem(widget.system.id);
  }

  void _setVesselFilter(String mode) {
    setState(() => _vesselFilter = mode);
    _viewerController.setVesselFilter(mode);
  }

  OrganModel _organForEntry(String meshKey, AnatomicalTerm term) {
    final note = AnatomyStudyNotes.forStructure(
      meshName: meshKey,
      nameTr: term.tr,
      nameLatin: term.la,
      systemId: widget.system.id,
    );
    return OrganModel(
      id: meshKey,
      nameTr: term.tr,
      nameLatin: term.la,
      nameEn: term.en,
      systemId: widget.system.id,
      systemNameTr: widget.system.nameTr,
      systemNameLatin: widget.system.nameLatin,
      glbModelPathMale: widget.system.glbModelPathsMale.first,
      glbModelPathFemale: widget.system.glbModelPathsMale.first,
      meshNodeNames: [meshKey],
      descriptionTr: note.summaryTr,
      clinicalNotesTr: note.clinicalNotesTr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCardio = widget.system.id == SystemIds.cardiovascular;

    final q = _searchQuery.trim().toLowerCase();
    final filtered = _allStructures.where((e) {
      if (isCardio && _vesselFilter != 'all') {
        final kind = AnatomyStudyNotes.detectVesselKind(e.key, SystemIds.cardiovascular);
        if (_vesselFilter == 'arteries' && kind != 'artery') return false;
        if (_vesselFilter == 'veins' && kind != 'vein') return false;
        if (_vesselFilter == 'heart' && kind != 'heart') return false;
      }
      if (q.isEmpty) return true;
      return e.value.tr.toLowerCase().contains(q) ||
          e.value.la.toLowerCase().contains(q) ||
          e.key.contains(q);
    }).toList();

    final systemLayers = [
      ViewerLayerConfig(
        systemId: widget.system.id,
        modelAssetPaths: widget.system.glbModelPathsMale,
        visible: true,
        opacity: widget.system.defaultOpacity,
        ghost: widget.system.xrayByDefault,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.system.nameTr, style: const TextStyle(fontSize: 16)),
            Text(
              widget.system.nameLatin,
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.center_focus_strong),
            tooltip: 'Kamerayı Sıfırla',
            onPressed: () => _viewerController.resetCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          // ÜST YARI: 3D SİSTEM SAHNESİ + DİSEKSİYON BUTONLARI
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                InteractiveModelViewer(
                  key: ValueKey('system_detail_${widget.system.id}'),
                  controller: _viewerController,
                  initialLayers: systemLayers,
                  onAnatomySelected: (sel) {
                    setState(() {
                      _selection = sel;
                      _selectedMeshName = AnatomyTerms.normalize(sel.meshName);
                    });
                    if (sel.fromLabel && mounted) {
                      showAnatomyQuickInfoSheet(
                        context,
                        meshName: sel.meshName,
                        nameTr: sel.nameTr,
                        nameLatin: sel.nameLatin,
                        systemId: sel.systemId,
                        onFocus3D: () => _viewerController.focusOnMesh(sel.meshName),
                        onIsolate3D: () => _viewerController.isolateSelected(),
                        onOpenFullDetail: () {
                          final norm = AnatomyTerms.normalize(sel.meshName);
                          final term = AnatomyTerms.resolve(sel.meshName);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(
                                organ: _organForEntry(norm, term),
                                initialFocusMesh: sel.meshName,
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                  onDissectionChanged: (st) {
                    if (mounted) setState(() => _dissection = st);
                  },
                  onPartDeselected: () {
                    setState(() {
                      _selection = null;
                      _selectedMeshName = '';
                    });
                  },
                ),
                // Hızlı diseksiyon araçları
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22).withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _toolIcon(Icons.visibility_off_outlined, 'Gizle', false,
                            () => _viewerController.hideSelected()),
                        _toolIcon(Icons.filter_center_focus, 'İzole Et', _dissection.isolated,
                            () => _viewerController.isolateSelected()),
                        _toolIcon(Icons.blur_circular, 'Komşuluğu Gör', _dissection.faded,
                            () => _viewerController.setFadeOthers(!_dissection.faded)),
                        _toolIcon(Icons.push_pin_outlined, '3D Pin', _dissection.pinCount > 0,
                            () => _viewerController.togglePinSelected()),
                        _toolIcon(Icons.undo, 'Geri Al', false,
                            () => _viewerController.undoDissection()),
                        _toolIcon(Icons.restore, 'Tümünü Göster', false, () {
                          _viewerController.restoreAll();
                          _viewerController.clearPins();
                        }),
                      ],
                    ),
                  ),
                ),

                // Seçilen yapı hızlı önizleme çubuğu
                if (_selection != null)
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B22).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF2BF5A5).withValues(alpha: 0.6)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _selection!.nameTr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                ClickableLatinBadge(
                                  nameLatin: _selection!.nameLatin,
                                  fontSize: 11,
                                  onTap: () {
                                    final sel = _selection!;
                                    showAnatomyQuickInfoSheet(
                                      context,
                                      meshName: sel.meshName,
                                      nameTr: sel.nameTr,
                                      nameLatin: sel.nameLatin,
                                      systemId: sel.systemId,
                                      onFocus3D: () =>
                                          _viewerController.focusOnMesh(sel.meshName),
                                      onIsolate3D: () =>
                                          _viewerController.isolateSelected(),
                                      onOpenFullDetail: () {
                                        final norm =
                                            AnatomyTerms.normalize(sel.meshName);
                                        final term =
                                            AnatomyTerms.resolve(sel.meshName);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => DetailScreen(
                                              organ: _organForEntry(norm, term),
                                              initialFocusMesh: sel.meshName,
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              final norm = AnatomyTerms.normalize(_selection!.meshName);
                              final term = AnatomyTerms.resolve(_selection!.meshName);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    organ: _organForEntry(norm, term),
                                    initialFocusMesh: _selection!.meshName,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.menu_book, size: 15, color: Color(0xFF2BF5A5)),
                            label: const Text('Ders Kartı',
                                style: TextStyle(color: Colors.white, fontSize: 11)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ALT YARI: SİSTEM ÖZETİ + ARAMA + DAMAR FİLTRESİ + TÜM 3D YAPILAR
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    widget.system.descriptionTr,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: isCardio
                          ? 'Damar ara (Örn: Aort, Karotis, Juguler, Femoral, Vena...)'
                          : 'Bu sistemde yapı ara (Türkçe veya Latince)...',
                      prefixIcon: const Icon(Icons.search, size: 19),
                      isDense: true,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                if (isCardio)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip('all', 'Tümü (${_allStructures.length})', Colors.teal),
                          const SizedBox(width: 6),
                          _filterChip('arteries', 'Atardamarlar (Arteriae)', const Color(0xFFE53935)),
                          const SizedBox(width: 6),
                          _filterChip('veins', 'Toplardamarlar (Venae)', const Color(0xFF1E88E5)),
                          const SizedBox(width: 6),
                          _filterChip('heart', 'Kalp (Cor)', const Color(0xFFAD1457)),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Text(
                    'Listelenen 3D Yapılar (${filtered.length})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      final isSelected = _selectedMeshName == entry.key;
                      final vesselKind = isCardio
                          ? AnatomyStudyNotes.detectVesselKind(entry.key, SystemIds.cardiovascular)
                          : 'none';
                      final dotColor = vesselKind == 'artery'
                          ? const Color(0xFFE53935)
                          : vesselKind == 'vein'
                              ? const Color(0xFF1E88E5)
                              : vesselKind == 'heart'
                                  ? const Color(0xFFAD1457)
                                  : widget.system.accentColor;

                      return ListTile(
                        dense: true,
                        selected: isSelected,
                        selectedTileColor: dotColor.withValues(alpha: 0.12),
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: dotColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            vesselKind == 'artery'
                                ? Icons.arrow_upward
                                : vesselKind == 'vein'
                                    ? Icons.arrow_downward
                                    : Icons.view_in_ar,
                            size: 16,
                            color: dotColor,
                          ),
                        ),
                        title: Text(
                          entry.value.tr,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: ClickableLatinBadge(
                              nameLatin: entry.value.la,
                              fontSize: 10.5,
                              onTap: () => showAnatomyQuickInfoSheet(
                                context,
                                meshName: entry.key,
                                nameTr: entry.value.tr,
                                nameLatin: entry.value.la,
                                systemId: widget.system.id,
                                onFocus3D: () =>
                                    _viewerController.focusOnMesh(entry.key),
                                onIsolate3D: () {
                                  _viewerController.focusOnMesh(entry.key);
                                  _viewerController.isolateSelected();
                                },
                                onOpenFullDetail: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DetailScreen(
                                        organ: _organForEntry(
                                            entry.key, entry.value),
                                        initialFocusMesh: entry.key,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.zoom_in, size: 19),
                              tooltip: '3D Modelde Odakla',
                              onPressed: () {
                                setState(() {
                                  _selectedMeshName = entry.key;
                                  _selection = AnatomySelection(
                                    meshName: entry.key,
                                    nameTr: entry.value.tr,
                                    nameLatin: entry.value.la,
                                    systemNameTr: widget.system.nameTr,
                                    systemNameLatin: widget.system.nameLatin,
                                    systemId: widget.system.id,
                                  );
                                });
                                _viewerController.focusOnMesh(entry.key);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.menu_book_outlined, size: 18),
                              tooltip: 'Türkçe Ders Kartı',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailScreen(
                                      organ: _organForEntry(entry.key, entry.value),
                                      initialFocusMesh: entry.key,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          setState(() {
                            _selectedMeshName = entry.key;
                            _selection = AnatomySelection(
                              meshName: entry.key,
                              nameTr: entry.value.tr,
                              nameLatin: entry.value.la,
                              systemNameTr: widget.system.nameTr,
                              systemNameLatin: widget.system.nameLatin,
                              systemId: widget.system.id,
                            );
                          });
                          _viewerController.focusOnMesh(entry.key);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String mode, String label, Color color) {
    final active = _vesselFilter == mode;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: active ? FontWeight.bold : FontWeight.w500,
          color: active ? Colors.white : null,
        ),
      ),
      selected: active,
      selectedColor: color,
      onSelected: (_) => _setVesselFilter(mode),
    );
  }

  Widget _toolIcon(IconData icon, String tip, bool active, VoidCallback onTap) {
    return Tooltip(
      message: tip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 17,
            color: active ? const Color(0xFF2BF5A5) : Colors.white,
          ),
        ),
      ),
    );
  }
}
