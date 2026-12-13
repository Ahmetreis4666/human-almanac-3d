import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/anatomy_study_notes.dart';
import '../../core/data/anatomy_terms.dart';
import '../../core/data/latin_glossary.dart';
import '../../core/data/organ_data.dart';
import '../../core/data/regional_and_clinical_data.dart';
import '../../core/widgets/anatomy_quick_info_sheet.dart';
import '../../core/widgets/interactive_model_viewer.dart';
import '../../core/widgets/latin_glossary_sheet.dart';
import '../../providers/study_progress_provider.dart';

/// 3D Modelde Bul (Pinpoint), Latince ↔ Türkçe Çoktan Seçmeli Sınav ve
/// Aralıklı Tekrar (Flashcard) ekranı.
class AnatomyQuizScreen extends StatefulWidget {
  const AnatomyQuizScreen({super.key});

  @override
  State<AnatomyQuizScreen> createState() => _AnatomyQuizScreenState();
}

class _AnatomyQuizScreenState extends State<AnatomyQuizScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<StudyProgressProvider>();
    final accPct = (progress.quizAccuracy * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anatomi Sınav & Çalışma',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Doğruluk: %$accPct • Seri: ${progress.currentStreak} • Kart: ${progress.masteredFlashcards.length}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Latince Anatomi Sözlüğü',
            icon: const Icon(Icons.translate),
            onPressed: () => showLatinGlossarySheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.touch_app_outlined, size: 18), text: '3D Modelde Bul'),
            Tab(icon: Icon(Icons.quiz_outlined, size: 18), text: 'TA2 Test'),
            Tab(icon: Icon(Icons.style_outlined, size: 18), text: 'Flashcard'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          _Pinpoint3DQuizTab(),
          _MultipleChoiceQuizTab(),
          _FlashcardStudyTab(),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 1: 3D MODELDE BUL (INTERACTIVE PINPOINT QUIZ)
// ═══════════════════════════════════════════════════════════════════════════
class _Pinpoint3DQuizTab extends StatefulWidget {
  const _Pinpoint3DQuizTab();

  @override
  State<_Pinpoint3DQuizTab> createState() => _Pinpoint3DQuizTabState();
}

class _Pinpoint3DQuizTabState extends State<_Pinpoint3DQuizTab> {
  final InteractiveModelViewerController _viewerCtrl =
      InteractiveModelViewerController();
  final Random _rng = Random();

  String _selectedSystem = SystemIds.skeletal;
  late List<QuizTarget> _pool;
  late QuizTarget _currentTarget;
  bool _showHint = false;
  bool? _lastCorrect;
  String _feedbackText = '';
  bool _revealed = false;
  int _sessionScore = 0;
  int _sessionAttempts = 0;

  static const _systemChoices = [
    (SystemIds.skeletal, 'İskelet'),
    (SystemIds.cardiovascular, 'Damarlar'),
    (SystemIds.muscular, 'Kaslar'),
    (SystemIds.nervous, 'Sinir'),
  ];

  @override
  void initState() {
    super.initState();
    _rebuildPool(_selectedSystem);
  }

  void _rebuildPool(String sysId) {
    _selectedSystem = sysId;
    _pool = RegionalAndClinicalData.quizBank
        .where((q) => q.systemId == sysId)
        .toList();
    if (_pool.isEmpty) {
      _pool = List.of(RegionalAndClinicalData.quizBank);
    }
    _pool.shuffle(_rng);
    _currentTarget = _pool.first;
    _showHint = false;
    _lastCorrect = null;
    _feedbackText = '';
    _revealed = false;
  }

  void _nextQuestion() {
    setState(() {
      if (_pool.length > 1) {
        final nextIdx = (_pool.indexOf(_currentTarget) + 1) % _pool.length;
        _currentTarget = _pool[nextIdx];
      }
      _showHint = false;
      _lastCorrect = null;
      _feedbackText = '';
      _revealed = false;
    });
    _viewerCtrl.clearSelection();
    _viewerCtrl.resetCamera();
  }

  String _stripSide(String s) {
    return AnatomyTerms.normalize(s)
        .replaceAll(RegExp(r'\b(left|right)\b'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void _handlePick(AnatomySelection sel) {
    if (_lastCorrect == true || _revealed) return;
    final pickedNorm = AnatomyTerms.normalize(sel.meshName);
    final targetNorm = AnatomyTerms.normalize(_currentTarget.meshKey);
    final isMatch = pickedNorm == targetNorm ||
        (_stripSide(pickedNorm).isNotEmpty &&
            _stripSide(pickedNorm) == _stripSide(targetNorm));

    final progress = context.read<StudyProgressProvider>();
    progress.recordQuizAnswer(isCorrect: isMatch, meshKey: targetNorm);
    _viewerCtrl.setSelectionColor(isMatch ? 'correct' : 'wrong');

    setState(() {
      _sessionAttempts += 1;
      _lastCorrect = isMatch;
      if (isMatch) {
        _sessionScore += 1;
        _feedbackText = 'Harika! Doğru yapı: ${sel.nameTr} (${sel.nameLatin})';
      } else {
        _feedbackText =
            'Seçtiğiniz: ${sel.nameTr} (${sel.nameLatin}). Tekrar deneyin veya cevabı görün.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sys = OrganData.systemFor(_selectedSystem);
    final targetTerm = AnatomyTerms.resolve(_currentTarget.meshKey);

    final layers = [
      ViewerLayerConfig(
        systemId: sys.id,
        modelAssetPaths: sys.glbModelPathsMale,
        visible: true,
        opacity: 1.0,
      ),
    ];

    return Column(
      children: [
        // Sistem seçici + oturum skoru
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _systemChoices.map((c) {
                      final active = _selectedSystem == c.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(c.$2, style: const TextStyle(fontSize: 11.5)),
                          selected: active,
                          onSelected: (_) {
                            setState(() => _rebuildPool(c.$1));
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF2BF5A5).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Skor: $_sessionScore/$_sessionAttempts',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2BF5A5),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Soru kartı
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161C28) : const Color(0xFFF3F7FB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _lastCorrect == true
                  ? const Color(0xFF2BF5A5)
                  : _lastCorrect == false
                      ? const Color(0xFFEF4444)
                      : Colors.grey.withValues(alpha: 0.25),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.my_location, size: 17, color: Color(0xFF2BF5A5)),
                  const SizedBox(width: 6),
                  const Text(
                    '3D MODELDE BULUN:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _currentTarget.difficulty,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                targetTerm.tr,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 3),
              ClickableLatinBadge(
                nameLatin: targetTerm.la,
                fontSize: 12.5,
                onTap: () => showAnatomyQuickInfoSheet(
                  context,
                  meshName: _currentTarget.meshKey,
                  nameTr: targetTerm.tr,
                  nameLatin: targetTerm.la,
                  systemId: _currentTarget.systemId,
                ),
              ),
              if (_showHint) ...[
                const SizedBox(height: 6),
                Text(
                  'İpucu: ${_currentTarget.hintTr}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.amber.shade200 : Colors.amber.shade900,
                  ),
                ),
              ],
              if (_feedbackText.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _feedbackText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: (_lastCorrect == true || _revealed)
                        ? const Color(0xFF05A660)
                        : const Color(0xFFEF4444),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _showHint = !_showHint),
                    icon: const Icon(Icons.lightbulb_outline, size: 15),
                    label: Text(_showHint ? 'İpucunu Gizle' : 'İpucu',
                        style: const TextStyle(fontSize: 11.5)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _revealed = true;
                        _feedbackText =
                            'Doğru yapı 3D sahnede odaklandı: ${targetTerm.tr}';
                      });
                      _viewerCtrl.focusOnMesh(
                        _currentTarget.meshKey,
                        colorMode: 'correct',
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined, size: 15),
                    label: const Text('3D’de Göster',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                  FilledButton.icon(
                    onPressed: _nextQuestion,
                    icon: const Icon(Icons.skip_next, size: 16),
                    label: const Text('Sonraki Soru',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 3D Quiz Sahnesi
        Expanded(
          child: InteractiveModelViewer(
            key: ValueKey('quiz_3d_$_selectedSystem'),
            controller: _viewerCtrl,
            initialLayers: layers,
            onLoaded: () {
              // Sınav sırasında oto etiket ve hover ipucunu kapat
              _viewerCtrl.setQuizMode(true);
            },
            onAnatomySelected: _handlePick,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 2: LATİNCE ↔ TÜRKÇE ÇOKTAN SEÇMELİ SINAV (TA2 TEST)
// ═══════════════════════════════════════════════════════════════════════════
class _MultipleChoiceQuizTab extends StatefulWidget {
  const _MultipleChoiceQuizTab();

  @override
  State<_MultipleChoiceQuizTab> createState() => _MultipleChoiceQuizTabState();
}

class _MultipleChoiceQuizTabState extends State<_MultipleChoiceQuizTab> {
  final Random _rng = Random();
  late QuizTarget _question;
  late List<QuizTarget> _options;
  bool _askLatin = true;
  String? _pickedKey;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
  }

  void _generateQuestion() {
    final bank = List<QuizTarget>.of(RegionalAndClinicalData.quizBank)
      ..shuffle(_rng);
    _question = bank.first;
    final distractors = bank
        .where((q) => q.meshKey != _question.meshKey)
        .take(3)
        .toList();
    _options = [_question, ...distractors]..shuffle(_rng);
    _askLatin = _rng.nextBool();
    _pickedKey = null;
  }

  void _selectOption(QuizTarget opt) {
    if (_pickedKey != null) return;
    final correct = opt.meshKey == _question.meshKey;
    context.read<StudyProgressProvider>().recordQuizAnswer(
          isCorrect: correct,
          meshKey: _question.meshKey,
        );
    setState(() => _pickedKey = opt.meshKey);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final qTerm = AnatomyTerms.resolve(_question.meshKey);
    final qNote = AnatomyStudyNotes.forStructure(
      meshName: _question.meshKey,
      nameTr: qTerm.tr,
      nameLatin: qTerm.la,
      systemId: _question.systemId,
    );
    final sys = OrganData.systemFor(_question.systemId);
    final answered = _pickedKey != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161C28) : const Color(0xFFF5F8FC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: sys.accentColor.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: sys.accentColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${sys.nameTr} • ${_question.difficulty}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : sys.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _askLatin
                    ? 'Aşağıdaki yapının Terminologia Anatomica (Latince) karşılığı hangisidir?'
                    : 'Aşağıdaki Latince (TA2) terimin Türkçe karşılığı hangisidir?',
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _askLatin ? qTerm.tr : qTerm.la,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  fontStyle: _askLatin ? FontStyle.normal : FontStyle.italic,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'İpucu: ${_question.hintTr}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._options.map((opt) {
          final term = AnatomyTerms.resolve(opt.meshKey);
          final label = _askLatin ? term.la : term.tr;
          final isRight = opt.meshKey == _question.meshKey;
          final isPicked = opt.meshKey == _pickedKey;

          Color borderColor = isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.1);
          Color? fillColor;
          if (answered) {
            if (isRight) {
              borderColor = const Color(0xFF2BF5A5);
              fillColor = const Color(0xFF2BF5A5).withValues(alpha: 0.16);
            } else if (isPicked) {
              borderColor = const Color(0xFFEF4444);
              fillColor = const Color(0xFFEF4444).withValues(alpha: 0.16);
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => _selectOption(opt),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: fillColor ??
                      (isDark ? const Color(0xFF141A24) : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          fontStyle:
                              _askLatin ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),
                    ),
                    if (answered && isRight)
                      const Icon(Icons.check_circle, color: Color(0xFF2BF5A5)),
                    if (answered && isPicked && !isRight)
                      const Icon(Icons.cancel, color: Color(0xFFEF4444)),
                  ],
                ),
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151E2B) : const Color(0xFFF3F8F6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF2BF5A5).withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${qTerm.tr} — ${qTerm.la}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  'Görev: ${qNote.functionTr}',
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showAnatomyQuickInfoSheet(
                        context,
                        meshName: _question.meshKey,
                        nameTr: qTerm.tr,
                        nameLatin: qTerm.la,
                        systemId: _question.systemId,
                      ),
                      icon: const Icon(Icons.info_outline, size: 16),
                      label: const Text('Detay Penceresi'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => setState(_generateQuestion),
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text('Sonraki Soru'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 3: ARALIKLI TEKRAR FLASHCARD (TÜRKÇE ↔ LATİNCE + KÖK ÇÖZÜMLEME)
// ═══════════════════════════════════════════════════════════════════════════
class _FlashcardStudyTab extends StatefulWidget {
  const _FlashcardStudyTab();

  @override
  State<_FlashcardStudyTab> createState() => _FlashcardStudyTabState();
}

class _FlashcardStudyTabState extends State<_FlashcardStudyTab> {
  int _index = 0;
  bool _flipped = false;

  void _advance(int delta) {
    final len = RegionalAndClinicalData.quizBank.length;
    setState(() {
      _index = (_index + delta + len) % len;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = context.watch<StudyProgressProvider>();
    final bank = RegionalAndClinicalData.quizBank;
    final card = bank[_index];
    final term = AnatomyTerms.resolve(card.meshKey);
    final sys = OrganData.systemFor(card.systemId);
    final note = AnatomyStudyNotes.forStructure(
      meshName: card.meshKey,
      nameTr: term.tr,
      nameLatin: term.la,
      systemId: card.systemId,
    );
    final tokens = LatinGlossary.analyze(term.la);
    final mastered = progress.isFlashcardMastered(card.meshKey);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Kart ${_index + 1} / ${bank.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const Spacer(),
              if (mastered)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2BF5A5).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Öğrenildi ✓',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2BF5A5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF151C28) : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: _flipped
                        ? const Color(0xFF2BF5A5).withValues(alpha: 0.65)
                        : sys.accentColor.withValues(alpha: 0.55),
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _flipped
                    ? SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              term.tr,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClickableLatinBadge(
                              nameLatin: term.la,
                              fontSize: 13.5,
                              onTap: () => showAnatomyQuickInfoSheet(
                                context,
                                meshName: card.meshKey,
                                nameTr: term.tr,
                                nameLatin: term.la,
                                systemId: card.systemId,
                              ),
                            ),
                            const Divider(height: 22),
                            const Text(
                              'NE İŞE YARAR?',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2BF5A5),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(note.functionTr,
                                style: const TextStyle(fontSize: 13.5, height: 1.45)),
                            const SizedBox(height: 12),
                            if (tokens.isNotEmpty) ...[
                              const Text(
                                'LATİNCE KÖKLER',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF38BDF8),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: tokens
                                    .map((t) => Chip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            '${t.token} = ${t.meaningTr}',
                                            style: const TextStyle(fontSize: 11),
                                          ),
                                        ))
                                    .toList(),
                              ),
                              const SizedBox(height: 12),
                            ],
                            const Text(
                              'KLİNİK İPUCU',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFEF6C00),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(note.clinicalNotesTr,
                                style: const TextStyle(fontSize: 12.5, height: 1.4)),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: sys.accentColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${sys.nameTr} • ${sys.nameLatin}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : sys.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            term.la,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2BF5A5),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            card.hintTr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.touch_app,
                                  size: 16, color: Colors.grey.shade500),
                              const SizedBox(width: 6),
                              Text(
                                'Türkçe anlamı ve görevini görmek için karta dokun',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton.outlined(
                onPressed: () => _advance(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    progress.markFlashcardMastered(card.meshKey, false);
                    _advance(1);
                  },
                  icon: const Icon(Icons.replay, size: 17),
                  label: const Text('Tekrar Et'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    progress.markFlashcardMastered(card.meshKey, true);
                    _advance(1);
                  },
                  icon: const Icon(Icons.check, size: 17),
                  label: const Text('Öğrendim ✓'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: () => _advance(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
