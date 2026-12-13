import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/study_progress_provider.dart';
import '../data/anatomy_study_notes.dart';
import '../data/latin_glossary.dart';
import '../data/organ_data.dart';
import 'latin_glossary_sheet.dart';

/// Latince/Türkçe anatomi adına tıklandığında 3D sahneden ayrılmadan açılan
/// "Ne İşe Yarar? / Özellikleri / Latince Kök Çözümleyici / Kişisel Not" penceresi.
Future<void> showAnatomyQuickInfoSheet(
  BuildContext context, {
  required String meshName,
  required String nameTr,
  required String nameLatin,
  required String systemId,
  String? customDescriptionTr,
  String? customClinicalTr,
  VoidCallback? onFocus3D,
  VoidCallback? onIsolate3D,
  VoidCallback? onOpenFullDetail,
}) {
  // Record structure viewed into StudyProgressProvider if available
  try {
    context.read<StudyProgressProvider>().recordStructureViewed(
          meshKey: meshName,
          nameTr: nameTr,
          nameLatin: nameLatin,
          systemId: systemId,
        );
  } catch (_) {}

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => AnatomyQuickInfoSheet(
      meshName: meshName,
      nameTr: nameTr,
      nameLatin: nameLatin,
      systemId: systemId,
      customDescriptionTr: customDescriptionTr,
      customClinicalTr: customClinicalTr,
      onFocus3D: onFocus3D,
      onIsolate3D: onIsolate3D,
      onOpenFullDetail: onOpenFullDetail,
    ),
  );
}

class AnatomyQuickInfoSheet extends StatefulWidget {
  final String meshName;
  final String nameTr;
  final String nameLatin;
  final String systemId;
  final String? customDescriptionTr;
  final String? customClinicalTr;
  final VoidCallback? onFocus3D;
  final VoidCallback? onIsolate3D;
  final VoidCallback? onOpenFullDetail;

  const AnatomyQuickInfoSheet({
    super.key,
    required this.meshName,
    required this.nameTr,
    required this.nameLatin,
    required this.systemId,
    this.customDescriptionTr,
    this.customClinicalTr,
    this.onFocus3D,
    this.onIsolate3D,
    this.onOpenFullDetail,
  });

  @override
  State<AnatomyQuickInfoSheet> createState() => _AnatomyQuickInfoSheetState();
}

class _AnatomyQuickInfoSheetState extends State<AnatomyQuickInfoSheet> {
  late final TextEditingController _noteController;
  bool _noteSavedToast = false;

  @override
  void initState() {
    super.initState();
    String existing = '';
    try {
      existing = context.read<StudyProgressProvider>().noteFor(widget.meshName);
    } catch (_) {}
    _noteController = TextEditingController(text: existing);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _savePersonalNote() {
    try {
      context
          .read<StudyProgressProvider>()
          .setNote(widget.meshName, _noteController.text);
      setState(() => _noteSavedToast = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _noteSavedToast = false);
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sys = OrganData.systemFor(widget.systemId);
    final note = AnatomyStudyNotes.forStructure(
      meshName: widget.meshName,
      nameTr: widget.nameTr,
      nameLatin: widget.nameLatin,
      systemId: widget.systemId,
      customDescriptionTr: widget.customDescriptionTr,
      customClinicalTr: widget.customClinicalTr,
    );
    final tokens = LatinGlossary.analyze(widget.nameLatin);

    StudyProgressProvider? progress;
    try {
      progress = context.watch<StudyProgressProvider>();
    } catch (_) {}
    final isBookmarked =
        progress?.isStructureBookmarked(widget.meshName) ?? false;

    final vesselBadge = note.vesselKind == 'artery'
        ? ('Atardamar • Arteria', const Color(0xFFE53935))
        : note.vesselKind == 'vein'
            ? ('Toplardamar • Vena', const Color(0xFF1E88E5))
            : note.vesselKind == 'heart'
                ? ('Kalp • Cor', const Color(0xFFAD1457))
                : null;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.42,
      maxChildSize: 0.94,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111621) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                  children: [
                    // ÜST ROZETLER + YER İMİ + KAPAT
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _badge(
                                '${sys.nameTr} • ${sys.nameLatin}',
                                sys.accentColor,
                                isDark,
                              ),
                              if (vesselBadge != null)
                                _badge(vesselBadge.$1, vesselBadge.$2, isDark),
                            ],
                          ),
                        ),
                        if (progress != null)
                          IconButton(
                            tooltip: isBookmarked
                                ? 'Yer İmlerinden Çıkar'
                                : 'Yapıyı Yer İmine Kaydet',
                            icon: Icon(
                              isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: isBookmarked
                                  ? const Color(0xFF2BF5A5)
                                  : null,
                            ),
                            onPressed: () {
                              progress!.toggleStructureBookmark(
                                meshKey: widget.meshName,
                                nameTr: widget.nameTr,
                                nameLatin: widget.nameLatin,
                                systemId: widget.systemId,
                              );
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // BAŞLIK (TÜRKÇE + LATİNCE TA2)
                    Text(
                      widget.nameTr,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.nameLatin,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? const Color(0xFF2BF5A5)
                            : theme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // HIZLI 3D AKSİYONLAR
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (widget.onFocus3D != null)
                          ActionChip(
                            avatar: const Icon(Icons.zoom_in, size: 16),
                            label: const Text('3D Odakla',
                                style: TextStyle(fontSize: 12)),
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onFocus3D!();
                            },
                          ),
                        if (widget.onIsolate3D != null)
                          ActionChip(
                            avatar:
                                const Icon(Icons.filter_center_focus, size: 16),
                            label: const Text('3D İzole Et',
                                style: TextStyle(fontSize: 12)),
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onIsolate3D!();
                            },
                          ),
                        if (widget.onOpenFullDetail != null)
                          ActionChip(
                            avatar: const Icon(Icons.open_in_new, size: 16),
                            label: const Text('Tam Ders Ekranı',
                                style: TextStyle(fontSize: 12)),
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onOpenFullDetail!();
                            },
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.translate, size: 16),
                          label: const Text('Latince Sözlük',
                              style: TextStyle(fontSize: 12)),
                          onPressed: () => showLatinGlossarySheet(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 1. NE İŞE YARAR? (FİZYOLOJİK GÖREV) — EN ÖNDE!
                    _infoBlock(
                      context,
                      icon: Icons.bolt_rounded,
                      title: 'Ne İşe Yarar? (Fizyolojik Görev)',
                      body: note.functionTr,
                      accent: const Color(0xFF00BFA5),
                      highlighted: true,
                    ),
                    const SizedBox(height: 10),

                    // 2. ANATOMİK TANIM & KONUM
                    _infoBlock(
                      context,
                      icon: Icons.info_outline,
                      title: 'Anatomik Tanım ve Konum',
                      body: note.summaryTr,
                      accent: const Color(0xFF38BDF8),
                    ),
                    const SizedBox(height: 10),

                    // 3. LATİNCE TERİM KÖK ÇÖZÜMLEYİCİ (ETİMOLOJİ)
                    if (tokens.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF161E2E)
                              : const Color(0xFFF3F7FB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF2BF5A5)
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_stories_outlined,
                                    size: 16, color: Color(0xFF2BF5A5)),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'Latince Terim Çözümleyici',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Kelime kelime anlam',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color:
                                        isDark ? Colors.white54 : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: tokens.map((t) {
                                return InkWell(
                                  onTap: () => showLatinGlossarySheet(
                                    context,
                                    initialQuery: t.token.replaceAll('.', ''),
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.06)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.14)
                                            : Colors.black
                                                .withValues(alpha: 0.1),
                                      ),
                                    ),
                                    child: RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: '${t.token} ',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontStyle: FontStyle.italic,
                                              color: isDark
                                                  ? const Color(0xFF2BF5A5)
                                                  : theme.primaryColor,
                                            ),
                                          ),
                                          TextSpan(text: '= ${t.meaningTr}'),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // 4. KÖKEN / TUTUNMA (ORİGO & İNSERSİYO / SEYİR)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _infoBlock(
                            context,
                            icon: Icons.call_split,
                            title: note.originLabel,
                            body: note.originValueTr,
                            accent: const Color(0xFF1E88E5),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _infoBlock(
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

                    // 5. KANLANMA & İNNERVASYON
                    _infoBlock(
                      context,
                      icon: Icons.hub_outlined,
                      title: 'Kanlanma, İnnervasyon ve Komşuluk',
                      body: note.vascularAndNerveTr,
                      accent: const Color(0xFFE53935),
                    ),
                    const SizedBox(height: 10),

                    // 6. KLİNİK KORELASYON & SINAV İPUCU
                    _infoBlock(
                      context,
                      icon: Icons.local_hospital_outlined,
                      title: 'Klinik Önemi & Sınav İpuçları',
                      body: note.clinicalNotesTr,
                      accent: const Color(0xFFEF6C00),
                      highlighted: true,
                    ),
                    const SizedBox(height: 12),

                    // 7. KİŞİSEL DERS NOTU (YEREL KAYIT)
                    if (progress != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF161B22)
                              : const Color(0xFFF6F8FB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.black.withValues(alpha: 0.07),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.edit_note,
                                    size: 18, color: Color(0xFFFBBF24)),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'Kişisel Çalışma Notum',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (_noteSavedToast)
                                  const Text(
                                    'Kaydedildi ✓',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2BF5A5),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _noteController,
                              maxLines: 2,
                              style: const TextStyle(fontSize: 12.5),
                              decoration: InputDecoration(
                                hintText:
                                    'Örn: Sınavda komşuluğu ve dal sırası sorulabilir...',
                                filled: true,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonalIcon(
                                onPressed: _savePersonalNote,
                                icon: const Icon(Icons.save_outlined, size: 16),
                                label: const Text('Notu Kaydet',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _badge(String text, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : color,
        ),
      ),
    );
  }

  Widget _infoBlock(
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
            : (isDark ? const Color(0xFF161B22) : const Color(0xFFF6F8FB)),
        borderRadius: BorderRadius.circular(13),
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
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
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

/// Herhangi bir Latince/Türkçe metni "tıkla ve özelliklerini gör" ipucuyla
/// şık bir tıklanabilir bileşen olarak sunar.
class ClickableLatinBadge extends StatelessWidget {
  final String nameLatin;
  final VoidCallback onTap;
  final double fontSize;

  const ClickableLatinBadge({
    super.key,
    required this.nameLatin,
    required this.onTap,
    this.fontSize = 12.5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? const Color(0xFF2BF5A5) : Theme.of(context).primaryColor;
    return Tooltip(
      message: 'Ne işe yaradığını ve özelliklerini görmek için tıkla',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.14 : 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  nameLatin,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: color,
                    decoration: TextDecoration.underline,
                    decorationStyle: TextDecorationStyle.dotted,
                    decorationColor: color.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.info_outline, size: fontSize + 2, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
