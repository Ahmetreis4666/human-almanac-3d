import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:human_almanac_3d/core/data/anatomy_study_notes.dart';
import 'package:human_almanac_3d/core/data/anatomy_terms.dart';
import 'package:human_almanac_3d/core/data/latin_glossary.dart';
import 'package:human_almanac_3d/core/data/organ_data.dart';
import 'package:human_almanac_3d/core/data/regional_and_clinical_data.dart';
import 'package:human_almanac_3d/core/widgets/anatomy_quick_info_sheet.dart';
import 'package:human_almanac_3d/providers/study_progress_provider.dart';

void main() {
  group('Unified Z-Anatomy Catalog, Vessel TA2 & Study Notes Tests', () {
    test('All 10 unified anatomical systems have Turkish, Latin and GLB paths', () {
      expect(OrganData.systems.length, 10);
      for (final sys in OrganData.systems) {
        expect(sys.nameTr.isNotEmpty, isTrue);
        expect(sys.nameLatin.isNotEmpty, isTrue);
        expect(sys.id.isNotEmpty, isTrue);
        expect(sys.glbModelPathsMale.isNotEmpty, isTrue);
      }
    });

    test('All 673 cardiovascular vessels resolve cleanly in Turkish and TA2 Latin', () {
      final vessels = AnatomyTerms.structuresForSystem(SystemIds.cardiovascular);
      expect(vessels.length, 673);

      final femoral = AnatomyTerms.lookup('Femoral artery.l');
      expect(femoral, isNotNull);
      expect(femoral!.tr, contains('Sol'));
      expect(femoral.la, 'Arteria femoralis sinistra');

      final jugular = AnatomyTerms.lookup('Internal jugular vein.r');
      expect(jugular, isNotNull);
      expect(jugular!.tr, contains('Sağ'));
      expect(jugular.la, 'Vena jugularis interna dextra');

      final aorticArch = AnatomyTerms.lookup('Aortic arch');
      expect(aorticArch, isNotNull);
      expect(aorticArch!.tr, 'Aort yayı');
      expect(aorticArch.la, 'Arcus aortae');

      final celiac = AnatomyTerms.lookup('Coeliac trunk');
      expect(celiac, isNotNull);
      expect(celiac!.tr, 'Çölyak gövde');
      expect(celiac.la, 'Truncus coeliacus');
    });

    test('AnatomyStudyNotes classifies arteries, veins and heart accurately', () {
      final artNote = AnatomyStudyNotes.forStructure(
        meshName: 'Femoral artery.l',
        nameTr: 'Sol uyluk (Femoral) arteri',
        nameLatin: 'Arteria femoralis sinistra',
        systemId: SystemIds.cardiovascular,
      );
      expect(artNote.vesselKind, 'artery');
      expect(artNote.clinicalNotesTr.isNotEmpty, isTrue);

      final veinNote = AnatomyStudyNotes.forStructure(
        meshName: 'Great saphenous vein.r',
        nameTr: 'Sağ büyük safen veni',
        nameLatin: 'Vena saphena magna dextra',
        systemId: SystemIds.cardiovascular,
      );
      expect(veinNote.vesselKind, 'vein');
      expect(veinNote.summaryTr.isNotEmpty, isTrue);
    });

    test('All organs in OrganData contain required TA2 fields', () {
      expect(OrganData.organs.isNotEmpty, isTrue);
      for (final organ in OrganData.organs) {
        expect(organ.id.isNotEmpty, isTrue);
        expect(organ.nameTr.isNotEmpty, isTrue);
        expect(organ.nameLatin.isNotEmpty, isTrue);
        expect(organ.systemNameTr.isNotEmpty, isTrue);
        expect(organ.systemNameLatin.isNotEmpty, isTrue);
        expect(organ.descriptionTr.isNotEmpty, isTrue);
      }
    });
  });

  group('Phase 1-4 Features: Latin Glossary, Clinical Cases, Quiz & Study Store', () {
    test('LatinGlossary analyzes TA2 anatomical terms into Turkish roots', () {
      expect(LatinGlossary.entries.length, greaterThanOrEqualTo(75));

      final arteryTokens = LatinGlossary.analyze('Arteria femoralis sinistra');
      expect(arteryTokens.map((t) => t.token.toLowerCase()),
          containsAll(['arteria', 'femoralis', 'sinistra']));

      final muscleTokens =
          LatinGlossary.analyze('M. flexor digitorum superficialis');
      expect(muscleTokens.length, greaterThanOrEqualTo(4));
      expect(muscleTokens.any((t) => t.meaningTr.contains('Bükücü')), isTrue);
    });

    test('All RegionalPresets, ClinicalCases & QuizBank keys exist in Z-Anatomy catalog', () {
      expect(RegionalAndClinicalData.regionalPresets.length, 6);
      for (final preset in RegionalAndClinicalData.regionalPresets) {
        expect(AnatomyTerms.lookup(preset.focusMesh), isNotNull,
            reason: 'Missing preset mesh: ${preset.focusMesh}');
      }

      expect(RegionalAndClinicalData.clinicalCases.length, 10);
      for (final c in RegionalAndClinicalData.clinicalCases) {
        expect(AnatomyTerms.lookup(c.focusMesh), isNotNull,
            reason: 'Missing clinical focusMesh: ${c.focusMesh}');
        for (final m in c.relatedMeshes) {
          expect(AnatomyTerms.lookup(m), isNotNull,
              reason: 'Missing clinical relatedMesh: $m');
        }
      }

      expect(RegionalAndClinicalData.quizBank.length, greaterThanOrEqualTo(50));
      for (final q in RegionalAndClinicalData.quizBank) {
        expect(AnatomyTerms.lookup(q.meshKey), isNotNull,
            reason: 'Missing quiz mesh: ${q.meshKey}');
      }
    });

    test('StudyProgressProvider tracks notes, bookmarks, history, quiz & flashcards', () {
      final store = StudyProgressProvider(enableDiskPersistence: false);

      store.setNote('aortic arch', 'T4 düzeyinde 3 ana dal verir.');
      expect(store.hasNote('Aortic arch'), isTrue);
      expect(store.noteFor('aortic arch'), contains('T4'));

      store.toggleStructureBookmark(
        meshKey: 'atlas c1',
        nameTr: 'Atlas (C1)',
        nameLatin: 'Atlas (Vertebra cervicalis I)',
        systemId: SystemIds.skeletal,
      );
      expect(store.isStructureBookmarked('atlas c1'), isTrue);
      expect(store.bookmarkedStructures.length, 1);

      store.recordQuizAnswer(isCorrect: true, meshKey: 'atlas c1');
      store.recordQuizAnswer(isCorrect: true, meshKey: 'aortic arch');
      store.recordQuizAnswer(isCorrect: false, meshKey: 'left femur');
      expect(store.totalQuizQuestions, 3);
      expect(store.correctQuizAnswers, 2);
      expect(store.bestStreak, 2);
      expect(store.currentStreak, 0);

      store.markFlashcardMastered('aortic arch', true);
      expect(store.isFlashcardMastered('aortic arch'), isTrue);
    });

    testWidgets('Tapping ClickableLatinBadge opens Quick Info modal with function & etymology',
        (WidgetTester tester) async {
      final progress = StudyProgressProvider(enableDiskPersistence: false);

      await tester.pumpWidget(
        ChangeNotifierProvider<StudyProgressProvider>.value(
          value: progress,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ClickableLatinBadge(
                    nameLatin: 'Arteria femoralis sinistra',
                    onTap: () => showAnatomyQuickInfoSheet(
                      context,
                      meshName: 'left femoral artery',
                      nameTr: 'Sol uyluk (Femoral) arteri',
                      nameLatin: 'Arteria femoralis sinistra',
                      systemId: SystemIds.cardiovascular,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Arteria femoralis sinistra'), findsOneWidget);
      await tester.tap(find.text('Arteria femoralis sinistra'));
      await tester.pumpAndSettle();

      expect(find.text('Ne İşe Yarar? (Fizyolojik Görev)'), findsOneWidget);

      final listFinder = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('Latince Terim Çözümleyici'),
        200,
        scrollable: listFinder,
      );
      expect(find.text('Latince Terim Çözümleyici'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Kişisel Çalışma Notum'),
        250,
        scrollable: listFinder,
      );
      expect(find.text('Kişisel Çalışma Notum'), findsOneWidget);
      expect(progress.studiedKeys.contains('left femoral artery'), isTrue);
    });
  });
}
