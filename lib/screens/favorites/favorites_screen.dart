import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/organ_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../models/organ_model.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/study_progress_provider.dart';
import '../details/detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  OrganModel _organForSaved(String meshKey, String nameTr, String nameLa, String sysId) {
    final sys = OrganData.systemFor(sysId);
    final note = AnatomyStudyNotes.forStructure(
      meshName: meshKey,
      nameTr: nameTr,
      nameLatin: nameLa,
      systemId: sysId,
    );
    return OrganModel(
      id: meshKey,
      nameTr: nameTr,
      nameLatin: nameLa,
      nameEn: meshKey,
      systemId: sys.id,
      systemNameTr: sys.nameTr,
      systemNameLatin: sys.nameLatin,
      glbModelPathMale: sys.glbModelPathsMale.first,
      glbModelPathFemale: sys.glbModelPathsMale.first,
      meshNodeNames: [meshKey],
      descriptionTr: note.summaryTr,
      clinicalNotesTr: note.clinicalNotesTr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final progress = context.watch<StudyProgressProvider>();
    final favOrgans = favoritesProvider.favorites;
    final bookmarks = progress.bookmarkedStructures;
    final notesEntries = progress.notes.entries.toList();
    final recent = progress.recentlyViewed;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Yer İmleri & Ders Notlarım',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Yer İmleri (${bookmarks.length + favOrgans.length})'),
              Tab(text: 'Notlarım (${notesEntries.length})'),
              Tab(text: 'Son (${recent.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: YER İMLİ 3D YAPILAR & FAVORİ ORGANLAR
            (bookmarks.isEmpty && favOrgans.isEmpty)
                ? _emptyState(
                    Icons.bookmark_border,
                    'Henüz yer imli veya favori yapınız yok.',
                    '3D atlasta herhangi bir yapının Latince adına tıklayıp yer imine ekleyebilirsiniz.',
                  )
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      ...bookmarks.map((b) {
                        final sys = OrganData.systemFor(b.systemId);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: sys.accentColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.bookmark,
                                  color: sys.accentColor, size: 20),
                            ),
                            title: Text(b.nameTr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ClickableLatinBadge(
                                  nameLatin: b.nameLatin,
                                  fontSize: 11,
                                  onTap: () => showAnatomyQuickInfoSheet(
                                    context,
                                    meshName: b.meshKey,
                                    nameTr: b.nameTr,
                                    nameLatin: b.nameLatin,
                                    systemId: b.systemId,
                                  ),
                                ),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 19),
                              onPressed: () => progress.toggleStructureBookmark(
                                meshKey: b.meshKey,
                                nameTr: b.nameTr,
                                nameLatin: b.nameLatin,
                                systemId: b.systemId,
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    organ: _organForSaved(
                                        b.meshKey, b.nameTr, b.nameLatin, b.systemId),
                                    initialFocusMesh: b.meshKey,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                      ...favOrgans.map((organ) {
                        final sys = OrganData.systemFor(organ.systemId);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: sys.accentColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.favorite,
                                  color: Colors.redAccent, size: 20),
                            ),
                            title: Text(organ.nameTr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ClickableLatinBadge(
                                  nameLatin: organ.nameLatin,
                                  fontSize: 11,
                                  onTap: () => showAnatomyQuickInfoSheet(
                                    context,
                                    meshName: organ.meshNodeNames.isNotEmpty
                                        ? organ.meshNodeNames.first
                                        : organ.id,
                                    nameTr: organ.nameTr,
                                    nameLatin: organ.nameLatin,
                                    systemId: organ.systemId,
                                  ),
                                ),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.favorite,
                                  color: Colors.redAccent),
                              onPressed: () =>
                                  favoritesProvider.toggleFavorite(organ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(organ: organ),
                                ),
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ),

            // TAB 2: KİŞİSEL DERS NOTLARIM
            notesEntries.isEmpty
                ? _emptyState(
                    Icons.edit_note,
                    'Henüz kişisel çalışma notu eklemediniz.',
                    'Herhangi bir yapının Latince adına tıklayıp açılan pencerede kendi sınav notunuzu kaydedebilirsiniz.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: notesEntries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final entry = notesEntries[idx];
                      final term = AnatomyTerms.resolve(entry.key);
                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => showAnatomyQuickInfoSheet(
                            context,
                            meshName: entry.key,
                            nameTr: term.tr,
                            nameLatin: term.la,
                            systemId: term.systemId,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        term.tr,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                      ),
                                    ),
                                    const Icon(Icons.edit_outlined, size: 16),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  term.la,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontStyle: FontStyle.italic,
                                    color: Color(0xFF2BF5A5),
                                  ),
                                ),
                                const Divider(height: 14),
                                Text(
                                  entry.value,
                                  style: const TextStyle(fontSize: 13, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

            // TAB 3: SON İNCELENEN YAPILAR
            recent.isEmpty
                ? _emptyState(
                    Icons.history,
                    'Henüz incelenen yapı geçmişi yok.',
                    '3D atlasta yapılara dokundukça burada listelenir.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: recent.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final item = recent[idx];
                      final sys = OrganData.systemFor(item.systemId);
                      return ListTile(
                        leading: Icon(Icons.history, color: sys.accentColor),
                        title: Text(item.nameTr,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13.5)),
                        subtitle: Text(
                          '${item.nameLatin} • ${sys.nameTr}',
                          style: const TextStyle(
                              fontSize: 11.5, fontStyle: FontStyle.italic),
                        ),
                        trailing: const Icon(Icons.info_outline, size: 18),
                        onTap: () => showAnatomyQuickInfoSheet(
                          context,
                          meshName: item.meshKey,
                          nameTr: item.nameTr,
                          nameLatin: item.nameLatin,
                          systemId: item.systemId,
                          onOpenFullDetail: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(
                                  organ: _organForSaved(item.meshKey, item.nameTr,
                                      item.nameLatin, item.systemId),
                                  initialFocusMesh: item.meshKey,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 58, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
