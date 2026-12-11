import 'package:flutter_test/flutter_test.dart';
import 'package:human_almanac_3d/core/data/anatomy_study_notes.dart';
import 'package:human_almanac_3d/core/data/anatomy_terms.dart';
import 'package:human_almanac_3d/core/data/organ_data.dart';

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
}
