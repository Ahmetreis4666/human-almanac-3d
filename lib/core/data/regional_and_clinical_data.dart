import 'anatomy_terms.dart';

/// Tek tıkla bölgesel katman açma ve kamera odaklama ön ayarı.
class RegionalPreset {
  final String id;
  final String titleTr;
  final String titleLatin;
  final String subtitleTr;
  final List<String> systems;
  final String focusMesh;

  const RegionalPreset({
    required this.id,
    required this.titleTr,
    required this.titleLatin,
    required this.subtitleTr,
    required this.systems,
    required this.focusMesh,
  });
}

/// Klinik vaka temelli 3D anatomi senaryosu.
class ClinicalCase {
  final String id;
  final String titleTr;
  final String titleLatin;
  final String specialtyTr;
  final String summaryTr;
  final String mechanismTr;
  final String examTipTr;
  final List<String> systems;
  final String focusMesh;
  final List<String> relatedMeshes;

  const ClinicalCase({
    required this.id,
    required this.titleTr,
    required this.titleLatin,
    required this.specialtyTr,
    required this.summaryTr,
    required this.mechanismTr,
    required this.examTipTr,
    required this.systems,
    required this.focusMesh,
    required this.relatedMeshes,
  });
}

/// 3D Pinpoint & Çoktan Seçmeli Sınav sorusu hedefi.
class QuizTarget {
  final String meshKey;
  final String systemId;
  final String hintTr;
  final String difficulty; // 'Temel' | 'Orta' | 'İleri'

  const QuizTarget({
    required this.meshKey,
    required this.systemId,
    required this.hintTr,
    this.difficulty = 'Temel',
  });
}

class RegionalAndClinicalData {
  RegionalAndClinicalData._();

  static const List<RegionalPreset> regionalPresets = [
    RegionalPreset(
      id: 'head_neck',
      titleTr: 'Baş & Boyun',
      titleLatin: 'Caput et Collum',
      subtitleTr: 'Kafatası, şah damarları ve kraniyal yapılar',
      systems: [SystemIds.skeletal, SystemIds.cardiovascular, SystemIds.nervous],
      focusMesh: 'frontal bone',
    ),
    RegionalPreset(
      id: 'thorax',
      titleTr: 'Toraks',
      titleLatin: 'Thorax',
      subtitleTr: 'Aort, koroner damarlar, akciğerler ve göğüs kafesi',
      systems: [SystemIds.skeletal, SystemIds.cardiovascular, SystemIds.respiratory],
      focusMesh: 'aortic arch',
    ),
    RegionalPreset(
      id: 'abdomen',
      titleTr: 'Karın',
      titleLatin: 'Abdomen',
      subtitleTr: 'Mide, portal ven, abdominal aort ve böbrekler',
      systems: [SystemIds.digestive, SystemIds.cardiovascular, SystemIds.urogenital],
      focusMesh: 'stomach',
    ),
    RegionalPreset(
      id: 'upper_limb',
      titleTr: 'Üst Ekstremite',
      titleLatin: 'Membrum superius',
      subtitleTr: 'Omuz kuşağı, humerus, biceps ve brakiyal arter',
      systems: [SystemIds.skeletal, SystemIds.muscular, SystemIds.cardiovascular],
      focusMesh: 'left humerus',
    ),
    RegionalPreset(
      id: 'lower_limb',
      titleTr: 'Alt Ekstremite',
      titleLatin: 'Membrum inferius',
      subtitleTr: 'Femur, diz bağları, femoral arter ve safen ven',
      systems: [SystemIds.skeletal, SystemIds.muscular, SystemIds.cardiovascular],
      focusMesh: 'left femur',
    ),
    RegionalPreset(
      id: 'spine_pelvis',
      titleTr: 'Omurga & Pelvis',
      titleLatin: 'Columna vertebralis',
      subtitleTr: 'Atlas (C1), Axis (C2), diskler ve sakrum',
      systems: [SystemIds.skeletal, SystemIds.joints, SystemIds.nervous],
      focusMesh: 'atlas c1',
    ),
  ];

  static const List<ClinicalCase> clinicalCases = [
    ClinicalCase(
      id: 'aortic_dissection',
      titleTr: 'Aort Diseksiyonu (Tip A)',
      titleLatin: 'Dissectio aortae',
      specialtyTr: 'Kardiyovasküler Cerrahi',
      summaryTr:
          'Çıkan aortun intima tabakasında yırtılma sonucu kanın damar duvar katmanları arasına girmesidir.',
      mechanismTr:
          'Yırtık çıkan aorttan (Aorta ascendens) aort yayına (Arcus aortae) ilerleyerek koroner ve karotis ağızlarını tıkayabilir; ani, sırta vuran yırtıcı göğüs ağrısı oluşturur.',
      examTipTr:
          'Aort yayı T4 (angulus sterni) düzeyindedir ve sırasıyla Truncus brachiocephalicus, A. carotis communis sinistra ve A. subclavia sinistra dallarını verir.',
      systems: [SystemIds.cardiovascular, SystemIds.skeletal],
      focusMesh: 'ascending aorta',
      relatedMeshes: ['ascending aorta', 'aortic arch', 'thoracic aorta', 'left coronary artery'],
    ),
    ClinicalCase(
      id: 'carpal_tunnel',
      titleTr: 'Karpal Tünel Sendromu',
      titleLatin: 'Syndroma canalis carpi',
      specialtyTr: 'Ortopedi & Nöroloji',
      summaryTr:
          'El bileğindeki karpal tünel içinde Nervus medianus sıkışmasına bağlı ilk 3,5 parmakta uyuşma ve tenar atrofi gelişir.',
      mechanismTr:
          'Median sinir el bileğinin palmar yüzünden geçerken ödem veya tekrarlayan zorlanma nedeniyle sıkışır; başparmak abdüksiyonu zayıflar.',
      examTipTr:
          'Phalen ve Tinel testleri pozitiftir. Scaphoid (sandal kemiği) kırıkları karpal bölge travmalarında anatomik enfiye çukurunda hassasiyet verir.',
      systems: [SystemIds.nervous, SystemIds.skeletal],
      focusMesh: 'left median nerve',
      relatedMeshes: ['left median nerve', 'left scaphoid bone', 'left radius'],
    ),
    ClinicalCase(
      id: 'rotator_cuff',
      titleTr: 'Rotator Manşet (Supraspinatus) Yırtığı',
      titleLatin: 'Ruptura musculi supraspinati',
      specialtyTr: 'Ortopedi & Spor Hekimliği',
      summaryTr:
          'Omuz abdüksiyonunun ilk 15°’sini başlatan M. supraspinatus tendonunun subakromiyal sıkışma sonucu yırtılmasıdır.',
      mechanismTr:
          'M. supraspinatus ve M. infraspinatus humerus başını glenoid çukurda stabilize eder. Yırtıkta kolu yana kaldırırken ağrılı ark (60°–120°) görülür.',
      examTipTr:
          'Rotator manşet (SITS): Supraspinatus, Infraspinatus, Teres minor, Subscapularis.',
      systems: [SystemIds.muscular, SystemIds.skeletal],
      focusMesh: 'left supraspinatus muscle',
      relatedMeshes: ['left supraspinatus muscle', 'left infraspinatus muscle', 'left scapula', 'left humerus'],
    ),
    ClinicalCase(
      id: 'sciatica',
      titleTr: 'Siyatik Sinir Sıkışması & Piriformis Sendromu',
      titleLatin: 'Ischialgia / Nervus ischiadicus',
      specialtyTr: 'Nöroloji & FTR',
      summaryTr:
          'Vücudun en kalın siniri olan Nervus ischiadicus’un L4–S3 kökleri veya gluteal bölgede M. piriformis altında sıkışmasıdır.',
      mechanismTr:
          'Kalçadan uyluk arkasına ve ayağa yayılan yanıcı ağrı oluşturur; bacak düz kaldırma (Lasègue) testi pozitiftir.',
      examTipTr:
          'N. ischiadicus popliteal fossa üstünde N. tibialis ve N. fibularis communis dallarına ayrılır.',
      systems: [SystemIds.nervous, SystemIds.muscular, SystemIds.skeletal],
      focusMesh: 'left sciatic nerve',
      relatedMeshes: ['left sciatic nerve', 'left piriformis muscle', 'sacrum', 'left tibial nerve'],
    ),
    ClinicalCase(
      id: 'acl_tear',
      titleTr: 'Ön Çapraz Bağ (ÖÇB) Yaralanması',
      titleLatin: 'Ruptura ligamenti cruciati anterioris',
      specialtyTr: 'Ortopedi & Travmatoloji',
      summaryTr:
          'Tibianın femura göre öne kaymasını engelleyen ön çapraz bağın ani dönme travmasıyla kopmasıdır.',
      mechanismTr:
          'Diz ekleminde boşalma hissi ve hemartroz gelişir; fizik muayenede Lachman ve Ön Çekmece testleri pozitiftir.',
      examTipTr:
          'Mutsuz üçlü (Unhappy Triad): ÖÇB + İç yan bağ (MCL) + Menisküs yaralanması.',
      systems: [SystemIds.joints, SystemIds.skeletal],
      focusMesh: 'left anterior cruciate ligament',
      relatedMeshes: ['left anterior cruciate ligament', 'left femur', 'left tibia', 'left patella'],
    ),
    ClinicalCase(
      id: 'carotid_stenosis',
      titleTr: 'Karotis Stenozu ve İskemik İnme',
      titleLatin: 'Stenosis arteriae carotidis internae',
      specialtyTr: 'Nöroloji & Damar Cerrahisi',
      summaryTr:
          'A. carotis communis çatallanmasında (bifurcatio carotidis) aterosklerotik plak birikiminin beyin dolaşımını azaltmasıdır.',
      mechanismTr:
          'İç şah damarından kopan mikroemboliler geçici görme kaybı (amaurosis fugax) veya karşı tarafta hemipareziye yol açabilir.',
      examTipTr:
          'A. carotis interna boyunda dal vermez; doğrudan kafa tabanından girip Willis poligonuna katılır.',
      systems: [SystemIds.cardiovascular, SystemIds.skeletal, SystemIds.nervous],
      focusMesh: 'left internal carotid artery',
      relatedMeshes: ['left common carotid artery', 'left internal carotid artery', 'left internal jugular vein'],
    ),
    ClinicalCase(
      id: 'dvt_venous',
      titleTr: 'Derin Ven Trombozu (DVT) ve Safen Yetmezliği',
      titleLatin: 'Thrombosis venae profundae',
      specialtyTr: 'Kalp Damar & Göğüs Hastalıkları',
      summaryTr:
          'Alt ekstremite derin toplardamarlarında (V. femoralis) pıhtı oluşumu ve akciğere emboli (PTE) riski taşıyan acil tablodur.',
      mechanismTr:
          'Pıhtı V. femoralis -> V. iliaca externa -> Vena cava inferior yoluyla sağ kalbe ve Truncus pulmonalis’e ulaşabilir.',
      examTipTr:
          'V. saphena magna vücudun en uzun yüzeyel venidir; medial malleol önünden başlar ve koroner bypass grefti olarak kullanılır.',
      systems: [SystemIds.cardiovascular, SystemIds.skeletal],
      focusMesh: 'left femoral vein',
      relatedMeshes: ['left femoral vein', 'left great saphenous vein', 'inferior vena cava abdominal part', 'pulmonary trunk'],
    ),
    ClinicalCase(
      id: 'coronary_mi',
      titleTr: 'Koroner Arter Tıkanıklığı (Miyokard İnfarktüsü)',
      titleLatin: 'Infarctus myocardii',
      specialtyTr: 'Kardiyoloji',
      summaryTr:
          'Sol veya sağ koroner arterin trombozu sonucu kalp kasının (miyokard) iskemik nekroza uğramasıdır.',
      mechanismTr:
          'A. coronaria sinistra sol ventrikül ön duvarı ve interventriküler septumun büyük kısmını besler; tıkanıklığı yüksek risklidir.',
      examTipTr:
          'Koroner arterler çıkan aortun başlangıcındaki Valsalva sinüslerinden çıkar ve esas olarak diyastolde dolar.',
      systems: [SystemIds.cardiovascular],
      focusMesh: 'left coronary artery',
      relatedMeshes: ['left coronary artery', 'right coronary artery', 'ascending aorta'],
    ),
    ClinicalCase(
      id: 'atlas_axis_trauma',
      titleTr: 'Atlas (C1) & Axis (C2) Servikal Travması',
      titleLatin: 'Articulatio atlantoaxialis',
      specialtyTr: 'Beyin ve Sinir Cerrahisi',
      summaryTr:
          'Başın "evet" (atlanto-oksipital) ve "hayır" (atlanto-aksiyel) hareketlerini sağlayan üst servikal omur travmalarıdır.',
      mechanismTr:
          'Atlas (C1) gövdesi olmayan halka şeklinde bir omurdur; Axis (C2) üzerindeki dens çıkıntısı etrafında dönerek baş rotasyonunun %50’sini sağlar.',
      examTipTr:
          'C1 aksiyel yüklenmede Jefferson kırığı; C2 pedikül kırığı ise Hangman kırığı olarak adlandırılır.',
      systems: [SystemIds.skeletal, SystemIds.joints],
      focusMesh: 'atlas c1',
      relatedMeshes: ['atlas c1', 'axis c2', 'intervertebral disc c2 c3'],
    ),
    ClinicalCase(
      id: 'portal_hypertension',
      titleTr: 'Portal Hipertansiyon',
      titleLatin: 'Hypertensio portalis (Vena portae hepatis)',
      specialtyTr: 'Gastroenteroloji & Genel Cerrahi',
      summaryTr:
          'Sindirim organlarından karaciğere venöz kan taşıyan Vena portae hepatis basıncının yükselmesidir.',
      mechanismTr:
          'Karaciğer içi direnç arttığında kan portokaval anastomozlara yönelir; özofagus varisleri, splenomegali ve asit gelişir.',
      examTipTr:
          'V. portae hepatis, pankreas boynu arkasında V. splenica ile V. mesenterica superior’un birleşmesiyle oluşur.',
      systems: [SystemIds.cardiovascular, SystemIds.digestive, SystemIds.lymphatic],
      focusMesh: 'hepatic portal vein',
      relatedMeshes: ['hepatic portal vein', 'stomach', 'spleen'],
    ),
  ];

  /// 3D "Modelde Bul" ve Latince-Türkçe Quiz için doğrulanmış soru havuzu.
  static const List<QuizTarget> quizBank = [
    // İskelet Sistemi
    QuizTarget(meshKey: 'frontal bone', systemId: SystemIds.skeletal, hintTr: 'Alın bölgesini oluşturan kafa kemiği.'),
    QuizTarget(meshKey: 'mandible', systemId: SystemIds.skeletal, hintTr: 'Kafatasındaki tek hareketli kemik (alt çene).'),
    QuizTarget(meshKey: 'atlas c1', systemId: SystemIds.skeletal, hintTr: 'Kafatasını taşıyan 1. boyun omuru (arkadan görünür).', difficulty: 'Orta'),
    QuizTarget(meshKey: 'axis c2', systemId: SystemIds.skeletal, hintTr: 'Dens çıkıntısı ile başın dönmesini sağlayan 2. boyun omuru.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'manubrium of sternum', systemId: SystemIds.skeletal, hintTr: 'Göğüs kemiğinin üst (sap) parçası.'),
    QuizTarget(meshKey: 'body of sternum', systemId: SystemIds.skeletal, hintTr: 'Göğüs kemiğinin ana orta gövdesi.'),
    QuizTarget(meshKey: 'left clavicle', systemId: SystemIds.skeletal, hintTr: 'S biçimli sol köprücük kemiği.'),
    QuizTarget(meshKey: 'left scapula', systemId: SystemIds.skeletal, hintTr: 'Sırtta yer alan üçgen biçimli sol kürek kemiği.'),
    QuizTarget(meshKey: 'left humerus', systemId: SystemIds.skeletal, hintTr: 'Sol üst kol kemiği.'),
    QuizTarget(meshKey: 'left radius', systemId: SystemIds.skeletal, hintTr: 'Ön kolda başparmak (dış) tarafındaki kemik.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left ulna', systemId: SystemIds.skeletal, hintTr: 'Ön kolda serçe parmak (iç) tarafındaki dirsek kemiği.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left scaphoid bone', systemId: SystemIds.skeletal, hintTr: 'El bileğinde en sık kırılan sandal biçimli kemik.', difficulty: 'İleri'),
    QuizTarget(meshKey: 'left hip bone', systemId: SystemIds.skeletal, hintTr: 'İlium, iskium ve pubisin birleştiği sol kalça kemiği.'),
    QuizTarget(meshKey: 'sacrum', systemId: SystemIds.skeletal, hintTr: 'Beş omurun kaynaşmasıyla oluşan kama biçimli omurga tabanı.'),
    QuizTarget(meshKey: 'left femur', systemId: SystemIds.skeletal, hintTr: 'İnsan vücudundaki en uzun ve en güçlü kemik.'),
    QuizTarget(meshKey: 'left patella', systemId: SystemIds.skeletal, hintTr: 'Vücudun en büyük sesamoid kemiği (diz kapağı).'),
    QuizTarget(meshKey: 'left tibia', systemId: SystemIds.skeletal, hintTr: 'Bacakta yük taşıyan ana iç yan kemiği (kaval kemiği).'),
    QuizTarget(meshKey: 'left fibula', systemId: SystemIds.skeletal, hintTr: 'Bacağın dış yanındaki ince kamış kemiği.'),

    // Kardiyovasküler Sistem (Atardamarlar & Toplardamarlar)
    QuizTarget(meshKey: 'ascending aorta', systemId: SystemIds.cardiovascular, hintTr: 'Sol karıncıktan çıkıp koroner arterleri veren ilk aort bölümü.'),
    QuizTarget(meshKey: 'aortic arch', systemId: SystemIds.cardiovascular, hintTr: 'Baş ve kollara 3 ana dal veren kemer biçimli aort bölümü.'),
    QuizTarget(meshKey: 'thoracic aorta', systemId: SystemIds.cardiovascular, hintTr: 'Göğüs boşluğu boyunca inen aort bölümü.'),
    QuizTarget(meshKey: 'abdominal aorta', systemId: SystemIds.cardiovascular, hintTr: 'Diyaframdan L4’e kadar uzanan karın aortu.'),
    QuizTarget(meshKey: 'superior vena cava', systemId: SystemIds.cardiovascular, hintTr: 'Baş, boyun ve üst ekstremitenin venöz kanını sağ atriyuma getiren ana ven.'),
    QuizTarget(meshKey: 'inferior vena cava abdominal part', systemId: SystemIds.cardiovascular, hintTr: 'Vücudun alt yarısının venöz kanını kalbe taşıyan ana toplardamar.'),
    QuizTarget(meshKey: 'pulmonary trunk', systemId: SystemIds.cardiovascular, hintTr: 'Sağ ventrikülden akciğerlere venöz kan götüren ana damar.'),
    QuizTarget(meshKey: 'left coronary artery', systemId: SystemIds.cardiovascular, hintTr: 'Sol ventrikül ve septumu besleyen ana kalp atardamarı.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left common carotid artery', systemId: SystemIds.cardiovascular, hintTr: 'Boynun sol yanında yükselen ana şah damarı.'),
    QuizTarget(meshKey: 'left internal carotid artery', systemId: SystemIds.cardiovascular, hintTr: 'Beyin ön dolaşımını sağlayan sol iç şah damarı.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left internal jugular vein', systemId: SystemIds.cardiovascular, hintTr: 'Baş ve beyin venöz drenajının ana toplardamarı.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left subclavian artery', systemId: SystemIds.cardiovascular, hintTr: 'Köprücük kemiği altından üst ekstremiteye uzanan ana arter.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left brachial artery', systemId: SystemIds.cardiovascular, hintTr: 'Tansiyon ölçümünde dinlenen üst kol arteri.'),
    QuizTarget(meshKey: 'left radial artery', systemId: SystemIds.cardiovascular, hintTr: 'El bileğinde nabız alınan dış yan ön kol arteri.'),
    QuizTarget(meshKey: 'left femoral artery', systemId: SystemIds.cardiovascular, hintTr: 'Kasık (inguinal) ligament altından uyluğa geçen ana arter.'),
    QuizTarget(meshKey: 'left femoral vein', systemId: SystemIds.cardiovascular, hintTr: 'Alt ekstremite derin venöz drenajının ana damarı.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left great saphenous vein', systemId: SystemIds.cardiovascular, hintTr: 'Vücudun en uzun yüzeyel toplardamarı.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left popliteal artery', systemId: SystemIds.cardiovascular, hintTr: 'Diz arkası çukurunda nabız alınabilen damar.', difficulty: 'İleri'),
    QuizTarget(meshKey: 'hepatic portal vein', systemId: SystemIds.cardiovascular, hintTr: 'Sindirim organlarından besinden zengin kanı karaciğere taşıyan ven.', difficulty: 'İleri'),

    // Kas Sistemi
    QuizTarget(meshKey: 'left sternocostal head of pectoralis major muscle', systemId: SystemIds.muscular, hintTr: 'Göğüs ön duvarındaki büyük adduktor kas.'),
    QuizTarget(meshKey: 'left acromial part of deltoid muscle', systemId: SystemIds.muscular, hintTr: 'Omza yuvarlak biçimini veren ve kolu 15°–90° kaldıran kas.'),
    QuizTarget(meshKey: 'left long head of biceps brachii', systemId: SystemIds.muscular, hintTr: 'Dirsek fleksiyonu ve ön kol supinasyonunu yapan iki başlı kol kası.'),
    QuizTarget(meshKey: 'left latissimus dorsi muscle', systemId: SystemIds.muscular, hintTr: 'Sırtın en geniş kası (tırmanıcı kası).'),
    QuizTarget(meshKey: 'left rectus femoris muscle', systemId: SystemIds.muscular, hintTr: 'Kuadriseps grubunun kalça fleksiyonu + diz ekstansiyonu yapan kası.'),
    QuizTarget(meshKey: 'left gluteus maximus muscle', systemId: SystemIds.muscular, hintTr: 'Kalça ekstansiyonunu sağlayan en hacimli kas.'),
    QuizTarget(meshKey: 'left supraspinatus muscle', systemId: SystemIds.muscular, hintTr: 'Omuz abdüksiyonunun ilk 15°’sini başlatan rotator manşet kası.', difficulty: 'İleri'),

    // Sinir, Eklem ve İç Organlar
    QuizTarget(meshKey: 'left sciatic nerve', systemId: SystemIds.nervous, hintTr: 'Vücudun en kalın periferik siniri.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'left median nerve', systemId: SystemIds.nervous, hintTr: 'Karpal tünel içinde sıkışan ön kol-el siniri.', difficulty: 'İleri'),
    QuizTarget(meshKey: 'left anterior cruciate ligament', systemId: SystemIds.joints, hintTr: 'Dizde tibianın öne kaymasını önleyen çapraz bağ.', difficulty: 'Orta'),
    QuizTarget(meshKey: 'superior lobe of left lung', systemId: SystemIds.respiratory, hintTr: 'Sol akciğerin üst lobu.'),
    QuizTarget(meshKey: 'stomach', systemId: SystemIds.digestive, hintTr: 'Asit ve enzimlerle mekanik/kimyasal sindirimi başlatan organ.'),
    QuizTarget(meshKey: 'left kidney', systemId: SystemIds.urogenital, hintTr: 'Kanı süzerek idrar oluşturan retroperitoneal organ.'),
    QuizTarget(meshKey: 'urinary bladder', systemId: SystemIds.urogenital, hintTr: 'Pelvis içinde idrarı depolayan kaslı organ.'),
    QuizTarget(meshKey: 'spleen', systemId: SystemIds.lymphatic, hintTr: 'Sol üst kadranda yer alan en büyük lenfoid organ.'),
  ];
}
