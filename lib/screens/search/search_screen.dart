import 'package:flutter/material.dart';

import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/organ_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../core/widgets/latin_glossary_sheet.dart';
import '../../models/organ_model.dart';
import '../details/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final List<MapEntry<String, AnatomicalTerm>> _allEntries;
  String _query = '';
  String _categoryFilter = 'all';

  @override
  void initState() {
    super.initState();
    _allEntries = AnatomyTerms.allMeshStructures();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final q = _query.trim().toLowerCase();
    final filtered = _allEntries.where((entry) {
      final sysId = entry.value.systemId;
      if (_categoryFilter == 'arteries') {
        if (sysId != SystemIds.cardiovascular) return false;
        if (AnatomyStudyNotes.detectVesselKind(entry.key, sysId) != 'artery') {
          return false;
        }
      } else if (_categoryFilter == 'veins') {
        if (sysId != SystemIds.cardiovascular) return false;
        if (AnatomyStudyNotes.detectVesselKind(entry.key, sysId) != 'vein') {
          return false;
        }
      } else if (_categoryFilter == 'viscera') {
        if (sysId != SystemIds.respiratory &&
            sysId != SystemIds.digestive &&
            sysId != SystemIds.urogenital) {
          return false;
        }
      } else if (_categoryFilter != 'all' && sysId != _categoryFilter) {
        return false;
      }

      if (q.isEmpty) return true;
      return entry.value.tr.toLowerCase().contains(q) ||
          entry.value.la.toLowerCase().contains(q) ||
          entry.key.contains(q) ||
          AnatomyTerms.systemNameTr(sysId).toLowerCase().contains(q);
    }).toList();

    final filters = [
      ('all', 'Tümü'),
      ('arteries', 'Atardamarlar'),
      ('veins', 'Toplardamarlar'),
      (SystemIds.skeletal, 'Kemikler'),
      (SystemIds.muscular, 'Kaslar'),
      (SystemIds.joints, 'Eklemler'),
      (SystemIds.nervous, 'Sinirler'),
      ('viscera', 'İç Organlar'),
      (SystemIds.lymphatic, 'Lenfatik'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tam Atlas Anatomi Arama',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              '2.903 Yapı • Türkçe & Latince (Terminologia Anatomica)',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => showLatinGlossarySheet(context),
            icon: const Icon(Icons.translate, size: 17),
            label: const Text('Latince Sözlük', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Örn: Aorta, Femoral, Juguler, Safen, Kalp, Femur, Deltoid...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _query = ''),
                      )
                    : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, idx) {
                  final f = filters[idx];
                  final active = _categoryFilter == f.$1;
                  return ChoiceChip(
                    label: Text(
                      f.$2,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    selected: active,
                    onSelected: (_) => setState(() => _categoryFilter = f.$1),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} Yapı Bulundu',
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off, size: 54, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Aradığınız anatomik terim bulunamadı.',
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length > 250 ? 250 : filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = filtered[index];
                        final sys = OrganData.systemFor(entry.value.systemId);
                        final vKind = AnatomyStudyNotes.detectVesselKind(
                            entry.key, entry.value.systemId);
                        final badgeColor = vKind == 'artery'
                            ? const Color(0xFFE53935)
                            : vKind == 'vein'
                                ? const Color(0xFF1E88E5)
                                : sys.accentColor;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                          leading: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              vKind == 'artery'
                                  ? Icons.arrow_upward
                                  : vKind == 'vein'
                                      ? Icons.arrow_downward
                                      : Icons.view_in_ar,
                              color: badgeColor,
                              size: 19,
                            ),
                          ),
                          title: Text(
                            entry.value.tr,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              ClickableLatinBadge(
                                nameLatin: entry.value.la,
                                fontSize: 11,
                                onTap: () => showAnatomyQuickInfoSheet(
                                  context,
                                  meshName: entry.key,
                                  nameTr: entry.value.tr,
                                  nameLatin: entry.value.la,
                                  systemId: entry.value.systemId,
                                  onOpenFullDetail: () {
                                    final note = AnatomyStudyNotes.forStructure(
                                      meshName: entry.key,
                                      nameTr: entry.value.tr,
                                      nameLatin: entry.value.la,
                                      systemId: entry.value.systemId,
                                    );
                                    final organ = OrganModel(
                                      id: entry.key,
                                      nameTr: entry.value.tr,
                                      nameLatin: entry.value.la,
                                      nameEn: entry.value.en,
                                      systemId: sys.id,
                                      systemNameTr: sys.nameTr,
                                      systemNameLatin: sys.nameLatin,
                                      glbModelPathMale: sys.glbModelPathsMale.first,
                                      glbModelPathFemale: sys.glbModelPathsMale.first,
                                      meshNodeNames: [entry.key],
                                      descriptionTr: note.summaryTr,
                                      clinicalNotesTr: note.clinicalNotesTr,
                                    );
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailScreen(
                                          organ: organ,
                                          initialFocusMesh: entry.key,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${sys.nameTr} • ${sys.nameLatin}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark ? Colors.white54 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.info_outline, size: 19),
                                tooltip: 'Hızlı Görev & Özellik Penceresi',
                                onPressed: () => showAnatomyQuickInfoSheet(
                                  context,
                                  meshName: entry.key,
                                  nameTr: entry.value.tr,
                                  nameLatin: entry.value.la,
                                  systemId: entry.value.systemId,
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 14),
                            ],
                          ),
                          onTap: () {
                            final note = AnatomyStudyNotes.forStructure(
                              meshName: entry.key,
                              nameTr: entry.value.tr,
                              nameLatin: entry.value.la,
                              systemId: entry.value.systemId,
                            );
                            final organ = OrganModel(
                              id: entry.key,
                              nameTr: entry.value.tr,
                              nameLatin: entry.value.la,
                              nameEn: entry.value.en,
                              systemId: sys.id,
                              systemNameTr: sys.nameTr,
                              systemNameLatin: sys.nameLatin,
                              glbModelPathMale: sys.glbModelPathsMale.first,
                              glbModelPathFemale: sys.glbModelPathsMale.first,
                              meshNodeNames: [entry.key],
                              descriptionTr: note.summaryTr,
                              clinicalNotesTr: note.clinicalNotesTr,
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(
                                  organ: organ,
                                  initialFocusMesh: entry.key,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
