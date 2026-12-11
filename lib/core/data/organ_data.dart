import 'package:flutter/material.dart';

import '../../models/organ_model.dart';
import '../constants/app_assets.dart';
import 'anatomy_terms.dart';

/// Central catalog of anatomical systems and structures shown in the atlas.
///
/// 3D models live in `assets/models/` — most are Human Reference Atlas (HRA)
/// 3D Reference Organs (CC BY 4.0, https://humanatlas.io). See
/// `THIRD_PARTY_NOTICES.md` for full attribution.
class OrganData {
  OrganData._();

  // ───────────────────────────── SYSTEMS ────────────────────────────────────
  static const List<AnatomySystemModel> systems = [
    AnatomySystemModel(
      id: SystemIds.skeletal,
      nameTr: 'İskelet Sistemi',
      nameLatin: 'Systema skeletale',
      nameEn: 'Skeletal System',
      descriptionTr:
          'Vücuda şekil veren, iç organları koruyan ve kaslara tutunma yüzeyi '
          'sağlayan kemiklerden oluşan sistemdir. Kemikler aynı zamanda kan '
          'hücrelerinin üretildiği ve kalsiyumun depolandığı canlı dokulardır.',
      glbModelPathsMale: [AppAssets.skeletalSystem],
      glbModelPathsFemale: [AppAssets.skeletalSystem],
      accentColor: Color(0xFFD7BE8B),
      defaultOpacity: 1.0,
      fallbackImagePath: 'assets/images/skeleton_system/skeleton_system.png',
    ),
    AnatomySystemModel(
      id: SystemIds.joints,
      nameTr: 'Eklemler ve Bağlar',
      nameLatin: 'Systema articulare',
      nameEn: 'Joints & Ligaments',
      descriptionTr:
          'Kemikleri birbirine bağlayan eklem kapsülleri, kıkırdaklar, menisküsler '
          've bağlardan oluşan; hareket açıklığını ve eklem stabilitesini sağlayan sistemdir.',
      glbModelPathsMale: [AppAssets.jointsSystem],
      glbModelPathsFemale: [AppAssets.jointsSystem],
      accentColor: Color(0xFF90A4AE),
      defaultOpacity: 1.0,
      fallbackImagePath: '',
    ),
    AnatomySystemModel(
      id: SystemIds.muscular,
      nameTr: 'Kas Sistemi',
      nameLatin: 'Systema musculare',
      nameEn: 'Muscular System',
      descriptionTr:
          'İskelet kasları, düz kaslar ve kalp kasından oluşan; hareketi, duruşu '
          've vücut ısısının düzenlenmesini sağlayan sistemdir.',
      glbModelPathsMale: [AppAssets.muscularSystem],
      glbModelPathsFemale: [AppAssets.muscularSystem],
      accentColor: Color(0xFFD9534F),
      defaultOpacity: 1.0,
      fallbackImagePath: 'assets/images/skeleton_system/leg.png',
    ),
    AnatomySystemModel(
      id: SystemIds.cardiovascular,
      nameTr: 'Kardiyovasküler Sistem',
      nameLatin: 'Systema cardiovasculare',
      nameEn: 'Cardiovascular System',
      descriptionTr:
          'Kalp, atardamarlar (Arteriae) ve toplardamarlardan (Venae) oluşan; '
          'oksijen, besin ve hormonları baştan ayak parmaklarına kadar taşıyan kapalı devre sistemdir.',
      glbModelPathsMale: [AppAssets.cardiovascularSystem],
      glbModelPathsFemale: [AppAssets.cardiovascularSystem],
      accentColor: Color(0xFFE53935),
      defaultOpacity: 1.0,
      fallbackImagePath:
          'assets/images/cardiovascular_system/cardiovascular_system.png',
    ),
    AnatomySystemModel(
      id: SystemIds.nervous,
      nameTr: 'Sinir Sistemi',
      nameLatin: 'Systema nervosum',
      nameEn: 'Nervous System',
      descriptionTr:
          'Beyin, omurilik, kraniyal ve periferik sinirler ile duyu organlarından '
          'oluşan; bilgiyi algılayan, işleyen ve vücut yanıtlarını yöneten sistemdir.',
      glbModelPathsMale: [AppAssets.nervousSystem],
      glbModelPathsFemale: [AppAssets.nervousSystem],
      accentColor: Color(0xFFE2B93B),
      defaultOpacity: 1.0,
      fallbackImagePath: 'assets/images/nervous_system/nervous_system.png',
    ),
    AnatomySystemModel(
      id: SystemIds.respiratory,
      nameTr: 'Solunum Sistemi',
      nameLatin: 'Systema respiratorium',
      nameEn: 'Respiratory System',
      descriptionTr:
          'Burun boşluğundan bronş ağacına ve akciğer loblarına uzanan; '
          'kan ile atmosfer arasında oksijen-karbondioksit değişimini sağlayan sistemdir.',
      glbModelPathsMale: [AppAssets.respiratorySystem],
      glbModelPathsFemale: [AppAssets.respiratorySystem],
      accentColor: Color(0xFF42A5F5),
      defaultOpacity: 1.0,
      fallbackImagePath:
          'assets/images/respiratory_system/respiratory_system.png',
    ),
    AnatomySystemModel(
      id: SystemIds.digestive,
      nameTr: 'Sindirim Sistemi',
      nameLatin: 'Systema digestorium',
      nameEn: 'Digestive System',
      descriptionTr:
          'Ağızdan rektuma uzanan sindirim kanalı ile karaciğer, safra kesesi '
          've pankreas gibi bezlerden oluşan; besinleri sindiren ve emen sistemdir.',
      glbModelPathsMale: [AppAssets.digestiveSystem],
      glbModelPathsFemale: [AppAssets.digestiveSystem],
      accentColor: Color(0xFFEF6C00),
      defaultOpacity: 1.0,
      fallbackImagePath:
          'assets/images/digestive_system/digestive_system.png',
    ),
    AnatomySystemModel(
      id: SystemIds.urogenital,
      nameTr: 'Üriner ve Üreme Sistemi',
      nameLatin: 'Systema urogenitale',
      nameEn: 'Urogenital System',
      descriptionTr:
          'Böbrekler, üreterler, mesane, böbreküstü bezleri ve üreme organlarını '
          'kapsar; sıvı-elektrolit dengesini, metabolik atılımı ve üremeyi sağlar.',
      glbModelPathsMale: [AppAssets.urogenitalSystem],
      glbModelPathsFemale: [AppAssets.urogenitalSystem],
      accentColor: Color(0xFF5C6BC0),
      defaultOpacity: 1.0,
      fallbackImagePath: '',
    ),
    AnatomySystemModel(
      id: SystemIds.lymphatic,
      nameTr: 'Lenfatik ve İmmün Sistem',
      nameLatin: 'Systema lymphoideum',
      nameEn: 'Lymphatic & Immune System',
      descriptionTr:
          'Lenf damarları, lenf düğümleri, dalak, timus ve bademciklerden '
          'oluşan; doku sıvısını geri taşıyan ve bağışıklık yanıtını düzenleyen sistemdir.',
      glbModelPathsMale: [AppAssets.lymphaticSystem],
      glbModelPathsFemale: [AppAssets.lymphaticSystem],
      accentColor: Color(0xFF26A69A),
      defaultOpacity: 1.0,
      fallbackImagePath: '',
    ),
    AnatomySystemModel(
      id: SystemIds.integumentary,
      nameTr: 'Örtü (Deri) Sistemi',
      nameLatin: 'Integumentum commune',
      nameEn: 'Integumentary System',
      descriptionTr:
          'Vücudu saran dış koruyucu kabuk (Cutis); termoregülasyon, duyu '
          'algısı ve mikroorganizmalara karşı ilk savunma bariyerini oluşturur.',
      glbModelPathsMale: [AppAssets.integumentarySystem],
      glbModelPathsFemale: [AppAssets.integumentarySystem],
      accentColor: Color(0xFF00897B),
      defaultOpacity: 0.16,
      fallbackImagePath: '',
      xrayByDefault: true,
    ),
  ];

  static AnatomySystemModel systemFor(String systemId) {
    return systems.firstWhere(
      (s) => s.id == systemId,
      orElse: () => systems.first,
    );
  }

  /// All structures, male entries first (female variants are resolved through
  /// [OrganModel.glbModelPathFemale] and the gender switch).
  static final List<OrganModel> organs = [
    ..._skeletal,
    ..._muscular,
    ..._cardiovascular,
    ..._nervous,
    ..._respiratory,
    ..._digestive,
    ..._urogenital,
    ..._lymphatic,
    ..._integumentary,
  ];

  // ──────────────────────────── SKELETAL ────────────────────────────────────
  static const List<OrganModel> _skeletal = [
    OrganModel(
      id: 'skull',
      nameTr: 'Kafatası',
      nameLatin: 'Cranium',
      nameEn: 'Skull',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: [
        'frontal bone',
        'parietal bone',
        'occipital bone',
        'temporal bone',
        'sphenoid bone',
        'ethmoid',
        'zygomatic bone',
        'maxilla',
        'mandible',
        'nasal bone',
        'lacrimal bone',
        'vomer',
        'palatine bone',
      ],
      descriptionTr:
          'Kafatası, beyin ve duyu organlarını koruyan 22 kemikten oluşur. '
          'Nörokranyum (beyin kutusu) ve viserokranyum (yüz iskeleti) olarak '
          'iki bölümde incelenir; eklemleri çoğunlukla sutura tipindedir.',
      clinicalNotesTr:
          'Kafa travmalarında epidural ve subdural hematom riski; foramen '
          'magnum hernisi hayatı tehdit eder. Suturalar yenidoğanda açık olup '
          'kafa içi basınç değişikliklerini tolere eder.',
      defaultCameraTarget: [0.0, 0.84, 0.01],
      cameraOrbit: [0.42, 1.2, 0.5],
      imagePath: 'assets/images/skeleton_system/skull.png',
    ),
    OrganModel(
      id: 'femur',
      nameTr: 'Uyluk Kemiği',
      nameLatin: 'Os femoris (Femur)',
      nameEn: 'Femur',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: ['left femur', 'right femur'],
      descriptionTr:
          'Vücudun en uzun ve en güçlü kemiğidir. Baş, boyun, trochanter major '
          've kondillerden oluşur; proksimalde kalça eklemini, distalde diz '
          'eklemini oluşturur.',
      clinicalNotesTr:
          'Yaşlılarda intertrokanterik kırıklar sık görülür; femur boyun '
          'kırıkları aseptik nekroz riski taşır. Kemik iliği naklinde allogreft '
          'kaynağı olarak da kullanılır.',
      defaultCameraTarget: [0.09, 0.37, 0.0],
      cameraOrbit: [0.5, 1.25, 0.6],
      imagePath: 'assets/images/skeleton_system/femur.png',
    ),
    OrganModel(
      id: 'humerus',
      nameTr: 'Kol Kemiği',
      nameLatin: 'Humerus',
      nameEn: 'Humerus',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: ['left humerus', 'right humerus'],
      descriptionTr:
          'Omuz ile dirsek arasındaki uzun kemiktir. Proksimalde kaput humeri '
          'glenoid kaviteye, distalde troklea ve kapitulum ön kol kemiklerine '
          'eklem yapar.',
      clinicalNotesTr:
          'Cerrahi boyun kırıklarında aksiller sinir ve arter yaralanması riski '
          'vardır; dirsek çevresi kırıklarda brakial arter nabzı kontrol '
          'edilmelidir.',
      defaultCameraTarget: [0.17, 0.62, 0.0],
      cameraOrbit: [0.38, 1.25, 0.55],
      imagePath: 'assets/images/skeleton_system/humerus.png',
    ),
    OrganModel(
      id: 'scapula',
      nameTr: 'Kürek Kemiği',
      nameLatin: 'Scapula',
      nameEn: 'Scapula',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: ['left scapula', 'right scapula'],
      descriptionTr:
          'Göğüs kafesinin arkasında yer alan yassı üçgen kemiktir. Spina '
          'scapulae, akromion ve processus coracoideus kas tutunma noktalarıdır; '
          'glenoid kavite omuz eklemini oluşturur.',
      clinicalNotesTr:
          'Skapula kanatlaşması (scapula alata) uzun torasik sinir felcinde '
          'görülür. Akromion morfolojisi subakromiyal sıkışma sendromunda '
          'belirleyicidir.',
      defaultCameraTarget: [0.15, 0.66, -0.07],
      cameraOrbit: [0.36, 1.3, 0.4],
      imagePath: 'assets/images/skeleton_system/scapula.png',
    ),
    OrganModel(
      id: 'clavicle',
      nameTr: 'Köprücük Kemiği',
      nameLatin: 'Clavicula',
      nameEn: 'Clavicle',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: ['left clavicle', 'right clavicle'],
      descriptionTr:
          'Sternum ile akromion arasında uzanan S biçimli kemiktir; omuz '
          'kemeri ile gövde arasındaki tek kemiksel bağlantıyı sağlar.',
      clinicalNotesTr:
          'Doğum travmasında en sık kırılan kemiktir. Kırıklar genellikle '
          'orta üçte birde olur; deplase kırıklarda subklavyan damar-sinir '
          'paketi yaralanabilir.',
      defaultCameraTarget: [0.09, 0.72, 0.06],
      cameraOrbit: [0.3, 1.35, 0.5],
    ),
    OrganModel(
      id: 'sternum',
      nameTr: 'Göğüs Kemiği',
      nameLatin: 'Sternum',
      nameEn: 'Sternum',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.sternumFemale,
      glbModelPathFemale: AppAssets.sternumFemale,
      meshNodeNames: ['manubrium', 'body of sternum', 'xiphoid process'],
      descriptionTr:
          'Göğüs ön duvarının ortasında yer alan yassı kemiktir; manubrium, '
          'korpus ve ksifoid çıkıntıdan oluşur. Kaburgalar kıkırdakla buraya '
          'bağlanır.',
      clinicalNotesTr:
          'Kardiyopulmoner resüsitasyonda göğüs basısı noktasıdır. Sternotomi '
          'kalp cerrahisinde standart yaklaşımdır; ksifoidde sternal foramen '
          'varlığı akupunktur sırasında organ yaralanmasına yol açabilir.',
      defaultCameraTarget: [0.0, 0.62, 0.09],
      cameraOrbit: [0.34, 1.3, 0.4],
      imagePath: 'assets/images/skeleton_system/thoracic_cage.png',
    ),
    OrganModel(
      id: 'ribs',
      nameTr: 'Kaburgalar',
      nameLatin: 'Costae',
      nameEn: 'Ribs',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: [
        'left first rib',
        'left second rib',
        'left third rib',
        'left fourth rib',
        'left fifth rib',
        'left sixth rib',
        'left seventh rib',
        'right first rib',
        'right second rib',
        'right third rib',
        'right fourth rib',
        'right fifth rib',
        'right sixth rib',
        'right seventh rib',
        'left eighth rib',
        'left ninth rib',
        'left tenth rib',
        'left eleventh rib',
        'left twelfth rib',
      ],
      descriptionTr:
          '12 çift kaburga göğüs kafesini oluşturur. İlk 7 çift gerçek '
          'kaburgadır ve doğrudan sternuma bağlanır; 8-10 arası yalancı, '
          '11-12 ise serbest (yüzen) kaburgalardır.',
      clinicalNotesTr:
          '4-9 arası kaburga kırıklarında pnömotoraks ve hemotoraks riski '
          'yüksektir. Üst kaburga kırıkları subklavyan damarlara, alt '
          'kaburgalar ise karaciğer ve dalağa eşlik eden yaralanmalara işaret '
          'edebilir.',
      defaultCameraTarget: [0.13, 0.6, 0.02],
      cameraOrbit: [0.55, 1.2, 0.6],
      imagePath: 'assets/images/skeleton_system/thoracic_cage.png',
    ),
    OrganModel(
      id: 'pelvis',
      nameTr: 'Leğen Kemiği',
      nameLatin: 'Pelvis ossea',
      nameEn: 'Bony Pelvis',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.pelvisMale,
      glbModelPathFemale: AppAssets.pelvisFemale,
      meshNodeNames: ['left hip bone', 'right hip bone'],
      descriptionTr:
          'Sakrum, koksiks ve iki kalça kemiğinin (os coxae) birleşmesiyle '
          'oluşan halka biçimli yapıdır. İlium, iskium ve pubis kemiklerinden '
          'oluşur; gövde ağırlığını alt ekstremitelere aktarır.',
      clinicalNotesTr:
          'Kadın pelvisi doğuma uygun olarak daha geniş ve basıktır. Pelvis '
          'kırıkları ciddi kan kaybına ve üretra yaralanmasına yol açabilir; '
          'pelvik halka instabilitesi acil stabilizasyon gerektirir.',
      defaultCameraTarget: [0.0, 0.48, 0.0],
      cameraOrbit: [0.5, 1.25, 0.5],
      imagePath: 'assets/images/skeleton_system/hip_bone.png',
    ),
    OrganModel(
      id: 'vertebral_column',
      nameTr: 'Omurga',
      nameLatin: 'Columna vertebralis',
      nameEn: 'Vertebral Column',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: [
        'cervical vertebra',
        'thoracic vertebra',
        'lumbar vertebra',
        'atlas',
        'axis',
      ],
      descriptionTr:
          '33 omurdan (7 servikal, 12 torasik, 5 lomber, 5 sakral, 4 koksigeal) '
          'oluşan esnek sütundur. Omurilik için kemiksel koruma sağlar ve '
          'gövde ağırlığını taşır.',
      clinicalNotesTr:
          'Lomber disk hernisi siyataljinin en sık nedenidir. Servikal travmada '
          'C1-C2 instabilitesi omurilik yaralanması açısından kritiktir; '
          'osteoporozda kompresyon kırıkları görülür.',
      defaultCameraTarget: [0.0, 0.55, -0.04],
      cameraOrbit: [0.55, 1.35, 1.0],
      imagePath: 'assets/images/skeleton_system/spine.png',
    ),
    OrganModel(
      id: 'patella',
      nameTr: 'Diz Kapağı',
      nameLatin: 'Patella',
      nameEn: 'Patella',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.kneeLeftMale,
      glbModelPathFemale: AppAssets.kneeLeftFemale,
      meshNodeNames: ['left patella', 'right patella'],
      descriptionTr:
          'Diz ekleminin önünde yer alan en büyük sesamoid kemiktir. Kuadriseps '
          'tendonu içine gömülüdür ve diz fleksiyonunda kaldıraç görevi görür.',
      clinicalNotesTr:
          'Patella kırıkları ekstansör mekanizmanın bütünlüğünü bozabilir. '
          'Patellofemoral ağrı sendromu genç sporcularda sık görülür.',
      defaultCameraTarget: [0.09, 0.26, 0.05],
      cameraOrbit: [0.32, 1.3, 0.5],
      imagePath: 'assets/images/skeleton_system/patella.png',
    ),
    OrganModel(
      id: 'tibia',
      nameTr: 'Kaval Kemiği',
      nameLatin: 'Tibia',
      nameEn: 'Tibia',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: ['left tibia', 'right tibia'],
      descriptionTr:
          'Bacağın iç yanındaki, ağırlık taşıyan büyük kemiktir. Proksimalde '
          'diz, distalde ayak bileği eklemine katılır; fibula ile birlikte alt '
          'bacak iskeletini oluşturur.',
      clinicalNotesTr:
          'Tibia plağının yüzeyel olması nedeniyle açık kırıklar sıktır. '
          'Kompartman sendromu ve damar yaralanması açısından dikkat '
          'gerektirir.',
      defaultCameraTarget: [0.08, 0.15, 0.0],
      cameraOrbit: [0.42, 1.25, 0.55],
    ),
    OrganModel(
      id: 'hand_bones',
      nameTr: 'El İskeleti',
      nameLatin: 'Ossa manus',
      nameEn: 'Bones of the Hand',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: [
        'left first metacarpal bone',
        'left second metacarpal bone',
        'left third metacarpal bone',
        'left fourth metacarpal bone',
        'left fifth metacarpal bone',
        'left scaphoid',
        'left lunate',
        'left pisiform',
        'left trapezium',
        'left trapezoid',
        'left capitate',
        'left hamate',
        'proximal phalanx of left thumb',
        'distal phalanx of left thumb',
      ],
      descriptionTr:
          '8 karpal, 5 metakarpal ve 14 falanks kemiğinden oluşur. Karpal '
          'tünellerden geçen tendonlar ve median sinir elin ince motor '
          'becerilerini sağlar.',
      clinicalNotesTr:
          'Skafoid kırıkları avasküler nekroz riski nedeniyle önemlidir. Karpal '
          'tünel sendromunda median sinir basısı görülür.',
      defaultCameraTarget: [0.26, 0.55, 0.06],
      cameraOrbit: [0.3, 1.3, 0.6],
      imagePath: 'assets/images/skeleton_system/hand.png',
    ),
    OrganModel(
      id: 'foot_bones',
      nameTr: 'Ayak İskeleti',
      nameLatin: 'Ossa pedis',
      nameEn: 'Bones of the Foot',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.skeletonMale,
      glbModelPathFemale: AppAssets.skeletonFemale,
      meshNodeNames: [
        'left calcaneus',
        'left talus',
        'left navicular bone',
        'left cuboid bone',
        'left medial cuneiform bone',
        'left intermediate cuneiform bone',
        'left lateral cuneiform bone',
        'left first metatarsal bone',
        'left second metatarsal bone',
        'left first metatarsal bone',
      ],
      descriptionTr:
          '7 tarsal, 5 metatarsal ve 14 falanks kemiğinden oluşur. Longitudinal '
          've transvers arkları ağırlık dağılımını ve yürüyüş sırasında şok '
          'emilimini sağlar.',
      clinicalNotesTr:
          'Topuk ağrısının sık nedeni plantar fasiittir. Kalkaneus kırıkları '
          'subtalar artroz riski taşır; diyabetik hastalarda nöropatik '
          'ülserler kemik enfeksiyonuna ilerleyebilir.',
      defaultCameraTarget: [0.09, 0.03, 0.02],
      cameraOrbit: [0.3, 1.2, 0.7],
      imagePath: 'assets/images/skeleton_system/foot.png',
    ),
    OrganModel(
      id: 'intervertebral_disk',
      nameTr: 'Omurlar Arası Disk',
      nameLatin: 'Discus intervertebralis',
      nameEn: 'Intervertebral Disc',
      systemId: SystemIds.skeletal,
      systemNameTr: 'İskelet Sistemi',
      systemNameLatin: 'Systema skeletale',
      glbModelPathMale: AppAssets.intervertebralDiskMale,
      glbModelPathFemale: AppAssets.intervertebralDiskFemale,
      meshNodeNames: ['VH_M_intervertebral_disk'],
      descriptionTr:
          'Nukleus pulposus ve anulus fibrosustan oluşan fibrokartilaj '
          'yastıklardır. Omurlar arasındaki yükü dağıtır ve omurganın esnek '
          'hareketine izin verir.',
      clinicalNotesTr:
          'Dejenerasyon yaşla birlikte artar; disk hernisi sinir kökü basısına '
          'yol açar. En sık L4-L5 ve L5-S1 seviyelerinde görülür.',
      defaultCameraTarget: [0.0, 0.45, -0.02],
      cameraOrbit: [0.45, 1.35, 1.0],
      imagePath: 'assets/images/skeleton_system/spine.png',
    ),
  ];

  // ──────────────────────────── MUSCULAR ────────────────────────────────────
  static const List<OrganModel> _muscular = [
    OrganModel(
      id: 'pectoralis_major',
      nameTr: 'Büyük Göğüs Kası',
      nameLatin: 'Musculus pectoralis major',
      nameEn: 'Pectoralis Major',
      systemId: SystemIds.muscular,
      systemNameTr: 'Kas Sistemi',
      systemNameLatin: 'Systema musculare',
      meshNodeNames: ['musculus pectoralis major'],
      descriptionTr:
          'Klips ve sternumdan humerusun krista tuberkuli majörüne uzanan geniş '
          'göğüs kasıdır. Kolun addüksiyonu ve iç rotasyonunda görev alır.',
      clinicalNotesTr:
          'Mastektomi sonrası kas koruyucu cerrahi planlamasında kritiktir; '
          'meme rekonstrüksiyonunda kas flebi olarak kullanılır.',
      defaultCameraTarget: [0.1, 0.66, 0.08],
      cameraOrbit: [0.42, 1.2, 0.5],
    ),
    OrganModel(
      id: 'biceps_brachii',
      nameTr: 'İki Başlı Kol Kası',
      nameLatin: 'Musculus biceps brachii',
      nameEn: 'Biceps Brachii',
      systemId: SystemIds.muscular,
      systemNameTr: 'Kas Sistemi',
      systemNameLatin: 'Systema musculare',
      meshNodeNames: ['musculus biceps brachii'],
      descriptionTr:
          'Skapula ve humerustan iki başla başlayıp radiusa tutunan kas; ön kolun '
          'supinasyonu ve dirsek fleksiyonunu sağlar.',
      clinicalNotesTr:
          'Distal tendon rüptürü (Popeye belirtisi) sık görülür; şişlik ve '
          'dirsek ön yüzde güç kaybı ile ortaya çıkar.',
      defaultCameraTarget: [0.19, 0.56, 0.03],
      cameraOrbit: [0.34, 1.25, 0.5],
    ),
    OrganModel(
      id: 'rectus_abdominis',
      nameTr: 'Karın Düz Kası',
      nameLatin: 'Musculus rectus abdominis',
      nameEn: 'Rectus Abdominis',
      systemId: SystemIds.muscular,
      systemNameTr: 'Kas Sistemi',
      systemNameLatin: 'Systema musculare',
      meshNodeNames: ['musculus rectus abdominis'],
      descriptionTr:
          'Pubis ile kaburga kıkırdakları ve ksifoid arasında uzanan düz kas; '
          'gövde fleksiyonunu ve karın iç basıncının artırılmasını sağlar.',
      clinicalNotesTr:
          'Diyastazis rekti gebelikte sık görülür; karın duvarı fıtıklarında '
          'rekonstrüksiyon bu kasın fasyası kullanılarak yapılır.',
      defaultCameraTarget: [0.0, 0.45, 0.07],
      cameraOrbit: [0.42, 1.25, 0.4],
    ),
    OrganModel(
      id: 'quadriceps_femoris',
      nameTr: 'Dört Başlı Uyluk Kası',
      nameLatin: 'Musculus quadriceps femoris',
      nameEn: 'Quadriceps Femoris',
      systemId: SystemIds.muscular,
      systemNameTr: 'Kas Sistemi',
      systemNameLatin: 'Systema musculare',
      meshNodeNames: [
        'musculus quadriceps femoris',
        'musculus rectus femoris',
      ],
      descriptionTr:
          'Rektus femoris, vastus lateralis, vastus medialis ve vastus '
          'intermedius kaslarından oluşur; diz ekstansiyonunun ana motorudur.',
      clinicalNotesTr:
          'Kuadriseps tendon rüptürü yürüyüşü bozar; VMO atrofisi '
          'patellofemoral instabiliteye katkıda bulunur.',
      defaultCameraTarget: [0.1, 0.38, 0.06],
      cameraOrbit: [0.45, 1.25, 0.55],
    ),
    OrganModel(
      id: 'gastrocnemius',
      nameTr: 'Baldır İkiz Kası',
      nameLatin: 'Musculus gastrocnemius',
      nameEn: 'Gastrocnemius',
      systemId: SystemIds.muscular,
      systemNameTr: 'Kas Sistemi',
      systemNameLatin: 'Systema musculare',
      meshNodeNames: ['musculus gastrocnemius'],
      descriptionTr:
          'Femur kondillerinden başlayıp Aşil tendonu ile kalkaneusa tutunan '
          'yüzeyel baldır kası; ayak bileği plantar fleksiyonunu sağlar.',
      clinicalNotesTr:
          'Aşil tendon rüptürü ani plantar fleksiyon gücü kaybıyla belirginleşir; '
          'derin ven trombozu ayırıcı tanıda düşünülmelidir.',
      defaultCameraTarget: [0.08, 0.16, -0.04],
      cameraOrbit: [0.36, 1.3, 0.6],
    ),
  ];

  // ────────────────────────── CARDIOVASCULAR ────────────────────────────────
  static const List<OrganModel> _cardiovascular = [
    OrganModel(
      id: 'heart',
      nameTr: 'Kalp',
      nameLatin: 'Cor',
      nameEn: 'Heart',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.heartMale,
      glbModelPathFemale: AppAssets.heartFemale,
      meshNodeNames: [
        'VH_M_heart',
        'VH_M_heart_left_ventricle',
        'VH_M_heart_right_ventricle',
        'VH_M_left_cardiac_atrium',
        'VH_M_right_cardiac_atrium',
        'VH_M_interventricular_septum',
      ],
      descriptionTr:
          'Göğüs boşluğunun ortasında, mediastinumda yer alan dört odacıklı '
          'kaslı pompa. Sağ kalp akciğerlere venöz kanı, sol kalp tüm vücuda '
          'arteryel kanı pompalar.',
      clinicalNotesTr:
          'Koroner arter hastalığı miyokard enfarktüsünün ana nedenidir. '
          'Aort darlığı senkop, anjina ve dispne üçlüsüyle bulgu verebilir.',
      defaultCameraTarget: [0.02, 0.47, 0.05],
      cameraOrbit: [0.3, 1.25, 0.7],
      imagePath: 'assets/images/cardiovascular_system/heart.png',
    ),
    OrganModel(
      id: 'blood_vasculature',
      nameTr: 'Kan Damar Ağı',
      nameLatin: 'Vasa sanguinea',
      nameEn: 'Blood Vasculature',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.bloodVasculatureMale,
      glbModelPathFemale: AppAssets.bloodVasculatureFemale,
      meshNodeNames: ['VH_M_blood_vasculature', 'VH_M_aorta', 'VH_M_vena_cava'],
      descriptionTr:
          'Arterler, venler ve kılcal damarlardan oluşan yaklaşık 100.000 km '
          'uzunluğundaki ağ; doku perfüzyonunu ve ısı düzenlenmesini sağlar.',
      clinicalNotesTr:
          'Ateroskleroz arteriyel daralmaya yol açar; venöz yetmezlik alt '
          'ekstremitede ödem ve ülsere neden olur.',
      defaultCameraTarget: [0.0, 0.45, 0.0],
      cameraOrbit: [0.95, 1.3, 0.6],
      imagePath: 'assets/images/cardiovascular_system/arteries_and_veins.png',
    ),
    OrganModel(
      id: 'aorta',
      nameTr: 'Aort',
      nameLatin: 'Aorta',
      nameEn: 'Aorta',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.bloodVasculatureMale,
      glbModelPathFemale: AppAssets.bloodVasculatureFemale,
      meshNodeNames: ['VH_M_aorta'],
      descriptionTr:
          'Sol karıncıktan çıkan ve tüm vücuda oksijenli kan taşıyan en büyük '
          'arter. Asendan, arkus, desendan torasik ve abdominal bölümlerden '
          'oluşur.',
      clinicalNotesTr:
          'Aort anevrizması sessiz seyreder ve rüptürde ölümcüldür. Aort '
          'diseksiyonunda yırtıcı göğüs ağrısı tipiktir.',
      defaultCameraTarget: [0.0, 0.5, -0.02],
      cameraOrbit: [0.55, 1.3, 0.8],
    ),
    OrganModel(
      id: 'vena_cava',
      nameTr: 'Vena Kava',
      nameLatin: 'Vena cava',
      nameEn: 'Vena Cava',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.bloodVasculatureMale,
      glbModelPathFemale: AppAssets.bloodVasculatureFemale,
      meshNodeNames: ['VH_M_vena_cava'],
      descriptionTr:
          'Vücudun sistemik venöz kanını sağ atriyuma taşıyan en büyük ven. '
          'Superior vena kava baş-boyun ve üst ekstremiteden, inferior vena '
          'kava alt gövdeden kan getirir.',
      clinicalNotesTr:
          'Superior vena kava sendromu yüzde ödem ve dispne ile bulgu verir; '
          'santral venöz kateterlerde tromboz riski vardır.',
      defaultCameraTarget: [0.02, 0.5, -0.04],
      cameraOrbit: [0.55, 1.3, 0.8],
    ),
    OrganModel(
      id: 'pulmonary_trunk',
      nameTr: 'Pulmoner Trunkus',
      nameLatin: 'Truncus pulmonalis',
      nameEn: 'Pulmonary Trunk',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.bloodVasculatureMale,
      glbModelPathFemale: AppAssets.bloodVasculatureFemale,
      meshNodeNames: [
        'VH_M_pulmonary_trunk',
        'VH_M_pulmonary_artery',
        'VH_M_pulmonary_artery_L',
        'VH_M_pulmonary_artery_R',
      ],
      descriptionTr:
          'Sağ karıncıktan çıkan ve iki pulmoner artere ayrılan büyük damar. '
          'Vücuttaki tek venöz kan taşıyan arterdir.',
      clinicalNotesTr:
          'Pulmoner emboli bu yatağın tıkanmasıdır ve ani dispne ile '
          'hipoksiye yol açar. Fallot tetralojisinde pulmoner darlık görülür.',
      defaultCameraTarget: [0.02, 0.52, 0.02],
      cameraOrbit: [0.4, 1.3, 0.7],
    ),
    OrganModel(
      id: 'pulmonary_veins',
      nameTr: 'Pulmoner Venler',
      nameLatin: 'Venae pulmonales',
      nameEn: 'Pulmonary Veins',
      systemId: SystemIds.cardiovascular,
      systemNameTr: 'Kardiyovasküler Sistem',
      systemNameLatin: 'Systema cardiovasculare',
      glbModelPathMale: AppAssets.bloodVasculatureMale,
      glbModelPathFemale: AppAssets.bloodVasculatureFemale,
      meshNodeNames: [
        'VH_M_pulmonary_vein',
        'VH_M_pulmonary_vein_L_sup',
        'VH_M_pulmonary_vein_L_inf',
        'VH_M_pulmonary_vein_R_sup',
        'VH_M_pulmonary_vein_R_inf',
      ],
      descriptionTr:
          'Akciğerlerden oksijenlenmiş kanı sol atriyuma taşıyan dört ven. '
          'Kanın pulmoner dolaşımdan sistemik dolaşıma geçişini sağlar.',
      clinicalNotesTr:
          'Atriyal fibrilasyonda pulmoner ven ostiumları ablasyon hedefidir. '
          'Anormal pulmoner venöz dönüş konjenital kalp hastalığı nedenidir.',
      defaultCameraTarget: [0.02, 0.5, 0.01],
      cameraOrbit: [0.38, 1.3, 0.6],
    ),
  ];

  // ───────────────────────────── NERVOUS ────────────────────────────────────
  static const List<OrganModel> _nervous = [
    OrganModel(
      id: 'brain',
      nameTr: 'Beyin',
      nameLatin: 'Encephalon',
      nameEn: 'Brain',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.brainMale,
      glbModelPathFemale: AppAssets.brainFemale,
      meshNodeNames: [
        'Allen_brain',
        'Allen_brain_Hemisphere_L',
        'Allen_frontal_lobe_L',
        'Allen_parietal_lobe_L',
        'Allen_temporal_lobe_L',
        'Allen_occipital_lobe_L',
        'Allen_insula_L',
      ],
      descriptionTr:
          'Kafatası içinde, serebrum, serebellum ve beyin sapından oluşan sinir '
          'sisteminin merkezi. Bilinç, bellek, duygu, hareket ve homeostazın '
          'düzenlenmesinden sorumludur.',
      clinicalNotesTr:
          'İnme (stroke) ani fokal nörolojik defisit ile bulgu verir. '
          'İntrakraniyal basınç artışı bradikardi, hipertansiyon ve solunum '
          'depresyonu (Cushing triadı) ile seyreder.',
      defaultCameraTarget: [0.0, 0.83, 0.0],
      cameraOrbit: [0.32, 1.25, 0.6],
      imagePath: 'assets/images/nervous_system/brain.png',
    ),
    OrganModel(
      id: 'spinal_cord',
      nameTr: 'Omurilik',
      nameLatin: 'Medulla spinalis',
      nameEn: 'Spinal Cord',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.spinalCordMale,
      glbModelPathFemale: AppAssets.spinalCordFemale,
      meshNodeNames: ['VH_M_spinal_cord'],
      descriptionTr:
          'Omurga kanalı içinde uzanan, beyin ile vücut arasında motor ve duyusal '
          'sinyalleri taşıyan sinir dokusu. Refleks merkezlerini de barındırır.',
      clinicalNotesTr:
          'C4 üstü lezyonlar diafragma felcine yol açar. BOS sızıntısı ve '
          'spinal şok travma sonrası erken dönemde görülebilir.',
      defaultCameraTarget: [0.0, 0.5, -0.04],
      cameraOrbit: [0.6, 1.35, 1.1],
      imagePath: 'assets/images/nervous_system/nervous.png',
    ),
    OrganModel(
      id: 'cerebellum',
      nameTr: 'Beyincik',
      nameLatin: 'Cerebellum',
      nameEn: 'Cerebellum',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.brainMale,
      glbModelPathFemale: AppAssets.brainFemale,
      meshNodeNames: ['Allen_cerebellum_L', 'Allen_cerebellum_R'],
      descriptionTr:
          'Arka kafa çukurunda yer alan, denge, koordinasyon ve motor öğrenmeden '
          'sorumlu yapı. Serebellar korteks, derin çekirdekler ve pedunkuluslardan '
          'oluşur.',
      clinicalNotesTr:
          'Lezyonlarında dizartri, ataksi ve niyet tremoru görülür. Alkol '
          'kötüye kullanımında vermis atrofisi tipiktir.',
      defaultCameraTarget: [0.0, 0.79, -0.07],
      cameraOrbit: [0.24, 1.35, 0.5],
    ),
    OrganModel(
      id: 'brainstem',
      nameTr: 'Beyin Sapı',
      nameLatin: 'Truncus encephali',
      nameEn: 'Brainstem',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.brainMale,
      glbModelPathFemale: AppAssets.brainFemale,
      meshNodeNames: [
        'Allen_midbrain_L',
        'Allen_pons_L',
        'Allen_medulla_oblongata_L',
      ],
      descriptionTr:
          'Mezensefalon, pons ve medulla oblongatadan oluşur. Kardiyorespiratuar '
          'merkezleri, kranial sinir çekirdeklerini ve yükselen/alçalan yolları '
          'barındırır.',
      clinicalNotesTr:
          'Beyin sapı ölümünde beyinsiz kardiyak aktivite sürer. Basıda '
          'solunum düzensizliği ve pupil refleks kaybı erken bulgulardır.',
      defaultCameraTarget: [0.0, 0.77, -0.02],
      cameraOrbit: [0.2, 1.35, 0.5],
    ),
    OrganModel(
      id: 'hippocampus',
      nameTr: 'Hipokampus',
      nameLatin: 'Hippocampus',
      nameEn: 'Hippocampus',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.brainMale,
      glbModelPathFemale: AppAssets.brainFemale,
      meshNodeNames: ['Allen_hippocampus_L', 'Allen_hippocampus_R'],
      descriptionTr:
          'Temporal lobun medialinde yer alan, kısa süreli belleğin uzun süreli '
          'belleğe dönüşmesinde ve mekânsal navigasyonda görevli yapı.',
      clinicalNotesTr:
          'Alzheimer hastalığında erken atrofi görülür. Mesial temporal skleroz '
          'dirençli temporal lob epilepsisinin sık nedenidir.',
      defaultCameraTarget: [0.06, 0.79, 0.01],
      cameraOrbit: [0.2, 1.3, 0.4],
    ),
    OrganModel(
      id: 'eye',
      nameTr: 'Göz',
      nameLatin: 'Bulbus oculi',
      nameEn: 'Eye',
      systemId: SystemIds.nervous,
      systemNameTr: 'Sinir Sistemi',
      systemNameLatin: 'Systema nervosum',
      glbModelPathMale: AppAssets.eyeLeftMale,
      glbModelPathFemale: AppAssets.eyeLeftFemale,
      meshNodeNames: [
        'VH_M_eye_L',
        'VH_M_retina_L',
        'VH_M_cornea_L',
        'VH_M_iris_L',
        'VH_M_macula_lutea_L',
        'VH_M_optic_disc_L',
        'VH_M_vitreous_humor_L',
      ],
      descriptionTr:
          'Işığı algılayıp retina üzerinde görüntüye dönüştüren duyu organı. '
          'Kornea, iris, lens, vitreus ve retinadan oluşur; optik sinir ile '
          'görsel kortekse bağlanır.',
      clinicalNotesTr:
          'Glokomda artmış göz içi basıncı optik sinir hasarına yol açar. '
          'Retina dekolmanı ani görme kaybı ve fotopsi ile bulgu verir.',
      defaultCameraTarget: [0.07, 0.83, 0.08],
      cameraOrbit: [0.14, 1.25, 0.5],
    ),
  ];

  // ───────────────────────────── RESPIRATORY ────────────────────────────────
  static const List<OrganModel> _respiratory = [
    OrganModel(
      id: 'lungs',
      nameTr: 'Akciğerler',
      nameLatin: 'Pulmones',
      nameEn: 'Lungs',
      systemId: SystemIds.respiratory,
      systemNameTr: 'Solunum Sistemi',
      systemNameLatin: 'Systema respiratorium',
      glbModelPathMale: AppAssets.lungMale,
      glbModelPathFemale: AppAssets.lungFemale,
      meshNodeNames: [
        'VH_M_lungs',
        'VH_M_lungs_L',
        'VH_M_lungs_R',
        'VH_M_lungs_L_upper_lobe',
        'VH_M_lungs_L_lower_lobe',
        'VH_M_lungs_R_upper_lobe',
        'VH_M_lungs_R_middle_lobe',
        'VH_M_lungs_R_lower_lobe',
      ],
      descriptionTr:
          'Göğüs boşluğunda, plevra ile sarılı süngerimsi organlar. Sol akciğer '
          'iki, sağ akciğer üç lobdan oluşur; alveollerde gaz değişimi yapılır.',
      clinicalNotesTr:
          'KOAH ve amfizemde hava hapsi görülür. Pnömotoraks akciğer '
          'kollapsına yol açar; akciğer kanseri en sık ölüm nedenleri arasındadır.',
      defaultCameraTarget: [0.0, 0.52, 0.0],
      cameraOrbit: [0.5, 1.25, 0.6],
      imagePath: 'assets/images/respiratory_system/lungs.png',
    ),
    OrganModel(
      id: 'trachea',
      nameTr: 'Soluk Borusu',
      nameLatin: 'Trachea',
      nameEn: 'Trachea',
      systemId: SystemIds.respiratory,
      systemNameTr: 'Solunum Sistemi',
      systemNameLatin: 'Systema respiratorium',
      glbModelPathMale: AppAssets.tracheaMale,
      glbModelPathFemale: AppAssets.tracheaFemale,
      meshNodeNames: ['VH_M_trachea'],
      descriptionTr:
          'Larinksten karina seviyesine kadar uzanan, C biçimli kıkırdak '
          'halkalarıyla desteklenmiş hava yolu. Mukus ve siliyer epitel ile '
          'temizlik sağlar.',
      clinicalNotesTr:
          'Yabancı cisim aspirasyonu çocuklarda sık; 4-5. halkada stenoz '
          'entübasyon sonrası gelişebilir. Trakeostomi uzun süreli ventilasyonda '
          'uygulanır.',
      defaultCameraTarget: [0.0, 0.67, 0.03],
      cameraOrbit: [0.34, 1.3, 0.5],
      imagePath: 'assets/images/respiratory_system/respiratory_system.png',
    ),
    OrganModel(
      id: 'larynx',
      nameTr: 'Gırtlak',
      nameLatin: 'Larynx',
      nameEn: 'Larynx',
      systemId: SystemIds.respiratory,
      systemNameTr: 'Solunum Sistemi',
      systemNameLatin: 'Systema respiratorium',
      glbModelPathMale: AppAssets.larynxMale,
      glbModelPathFemale: AppAssets.larynxFemale,
      meshNodeNames: ['VH_M_larynx'],
      descriptionTr:
          'Solunum yolunun başlangıcında, vokal kordları barındıran kıkırdaklı '
          'yapı. Ses üretimi, yutkunma ve hava yolu korumasında görev alır.',
      clinicalNotesTr:
          'Laringeal karsinom sigara ile güçlü ilişkilidir. Vokal kord '
          'paralizisi disfoni ve aspirasyon riski oluşturur.',
      defaultCameraTarget: [0.0, 0.74, 0.03],
      cameraOrbit: [0.24, 1.3, 0.5],
    ),
    OrganModel(
      id: 'main_bronchus',
      nameTr: 'Ana Bronş',
      nameLatin: 'Bronchus principalis',
      nameEn: 'Main Bronchus',
      systemId: SystemIds.respiratory,
      systemNameTr: 'Solunum Sistemi',
      systemNameLatin: 'Systema respiratorium',
      glbModelPathMale: AppAssets.mainBronchusMale,
      glbModelPathFemale: AppAssets.mainBronchusFemale,
      meshNodeNames: ['VH_M_main_bronchus', 'VH_M_bronchus'],
      descriptionTr:
          'Trakeanın ikiye ayrılmasıyla oluşan, akciğerlere giren hava yolları. '
          'Sağ ana bronş daha geniş ve diktir; bu nedenle aspirasyon sık sağa '
          'yerleşir.',
      clinicalNotesTr:
          'Bronşektazi tekrarlayan enfeksiyonlara yol açar. Yabancı cisim '
          'aspirasyonunda sağ alt lob tutulumu tipiktir.',
      defaultCameraTarget: [0.0, 0.63, 0.02],
      cameraOrbit: [0.4, 1.3, 0.5],
    ),
  ];

  // ───────────────────────────── DIGESTIVE ──────────────────────────────────
  static const List<OrganModel> _digestive = [
    OrganModel(
      id: 'liver',
      nameTr: 'Karaciğer',
      nameLatin: 'Hepar',
      nameEn: 'Liver',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.liverMale,
      glbModelPathFemale: AppAssets.liverFemale,
      meshNodeNames: [
        'VH_M_liver',
        'VH_M_liver_capsule',
        'VH_M_diaphragmatic_surface',
        'VH_M_porta_hepatis',
        'VH_M_couinaud_liver_segment',
      ],
      descriptionTr:
          'Vücudun en büyük iç organı; sağ üst kadranda, diyaframın altında yer '
          'alır. Karbonhidrat, protein ve lipid metabolizması, detoksifikasyon, '
          'safra üretimi ile pıhtılaşma faktörlerinin sentezinde görevlidir.',
      clinicalNotesTr:
          'Siroz portal hipertansiyon, asit ve özofagus varislerine yol açar. '
          'Hepatit B/C hepatoselüler karsinom riskini artırır.',
      defaultCameraTarget: [0.0, 0.37, 0.03],
      cameraOrbit: [0.4, 1.25, 0.6],
      imagePath: 'assets/images/digestive_system/liver.png',
    ),
    OrganModel(
      id: 'pancreas',
      nameTr: 'Pankreas',
      nameLatin: 'Pancreas',
      nameEn: 'Pancreas',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.pancreasMale,
      glbModelPathFemale: AppAssets.pancreasFemale,
      meshNodeNames: ['VH_M_pancreas'],
      descriptionTr:
          'Midenin arkasında retroperitoneal yerleşimli karma bez. Ekzokrin '
          'olarak sindirim enzimleri, endokrin olarak insülin ve glukagon salgılar.',
      clinicalNotesTr:
          'Akut pankreatit en sık safra taşı ve alkole bağlıdır. Baş bölgesi '
          'tümörleri ağrısız sarılıkla bulgu verebilir.',
      defaultCameraTarget: [0.01, 0.34, 0.02],
      cameraOrbit: [0.34, 1.3, 0.5],
      imagePath: 'assets/images/digestive_system/pancreas.png',
    ),
    OrganModel(
      id: 'small_intestine',
      nameTr: 'İnce Bağırsak',
      nameLatin: 'Intestinum tenue',
      nameEn: 'Small Intestine',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.smallIntestineMale,
      glbModelPathFemale: AppAssets.smallIntestineFemale,
      meshNodeNames: [
        'VH_M_small_intestine',
        'VH_M_duodenum',
        'VH_M_jejunum',
        'VH_M_ileum',
        'VH_M_ileum_terminal',
      ],
      descriptionTr:
          'Duodenum, jejunum ve ileumdan oluşan 6-7 metrelik sindirim kanalı. '
          'Villuslar ve mikrovilluslar yüzey alanını artırarak besin emilimini '
          'sağlar.',
      clinicalNotesTr:
          'Çölyak hastalığı villus atrofisiyle malabsorbsiyona yol açar. İnce '
          'bağırsak obstrüksiyonunda safralı kusma tipiktir.',
      defaultCameraTarget: [0.01, 0.28, 0.04],
      cameraOrbit: [0.4, 1.25, 0.5],
      imagePath: 'assets/images/digestive_system/small_intestine.png',
    ),
    OrganModel(
      id: 'large_intestine',
      nameTr: 'Kalın Bağırsak',
      nameLatin: 'Intestinum crassum',
      nameEn: 'Large Intestine',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.largeIntestineMale,
      glbModelPathFemale: AppAssets.largeIntestineFemale,
      meshNodeNames: [
        'VH_M_colon',
        'VH_M_ascending_colon',
        'VH_M_transverse_colon',
        'VH_M_descending_colon',
        'VH_M_sigmoid_colon',
        'VH_M_caecum',
        'VH_M_rectum',
        'VH_M_vermiform_appendix',
      ],
      descriptionTr:
          'Çekumdan rektuma uzanan yaklaşık 1,5 metrelik kolon. Su ve elektrolit '
          'emilimi yapar, dışkıyı şekillendirir ve mikrobiyotaya ev sahipliği '
          'yapar.',
      clinicalNotesTr:
          'Kolorektal karsinom taramasında kolonoskopi altın standarttır. Akut '
          'apandisit sağ alt kadran ağrısıyla başlar; divertikülit sol alt '
          'kadranda görülür.',
      defaultCameraTarget: [0.0, 0.28, 0.03],
      cameraOrbit: [0.46, 1.25, 0.5],
      imagePath: 'assets/images/digestive_system/large_intestine.png',
    ),
    OrganModel(
      id: 'omentum',
      nameTr: 'Omentum',
      nameLatin: 'Omentum majus',
      nameEn: 'Greater Omentum',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.omentumMale,
      glbModelPathFemale: AppAssets.omentumFemale,
      meshNodeNames: ['VH_M_omentum'],
      descriptionTr:
          'Mide ve transvers kolon arasında uzanan, yağ ve lenfoid doku içeren '
          'karın zarı katlantısı. Karın organlarını örter ve savunma hücreleri '
          'barındırır.',
      clinicalNotesTr:
          'Omental infarkt akut karın ağrısının nadir nedenidir. Over kanseri '
          'sık olarak omentuma metastaz yapar.',
      defaultCameraTarget: [0.0, 0.35, 0.08],
      cameraOrbit: [0.44, 1.3, 0.5],
    ),
    OrganModel(
      id: 'epiploic_appendage',
      nameTr: 'Epiploik Apandis',
      nameLatin: 'Appendices epiploicae',
      nameEn: 'Epiploic Appendages',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.epiploicAppendageMale,
      glbModelPathFemale: AppAssets.epiploicAppendageFemale,
      meshNodeNames: ['VH_M_epiploic_appendage'],
      descriptionTr:
          'Kolonun serozal yüzeyinde bulunan küçük yağ kesecikleri. Sayı ve '
          'konumları kişiden kişiye değişir; mekanik tampon görevi görür.',
      clinicalNotesTr:
          'Epiploik apandisit, akut apandisiti taklit eden kendi kendini '
          'sınırlayan inflamasyondur; gereksiz cerrahiyi önlemek için tanınmalıdır.',
      defaultCameraTarget: [0.02, 0.3, 0.06],
      cameraOrbit: [0.42, 1.3, 0.5],
    ),
    OrganModel(
      id: 'mouth',
      nameTr: 'Ağız Boşluğu',
      nameLatin: 'Cavitas oris',
      nameEn: 'Oral Cavity',
      systemId: SystemIds.digestive,
      systemNameTr: 'Sindirim Sistemi',
      systemNameLatin: 'Systema digestorium',
      glbModelPathMale: AppAssets.mouthMale,
      glbModelPathFemale: AppAssets.mouthFemale,
      meshNodeNames: ['VH_M_mouth'],
      descriptionTr:
          'Sindirim kanalının başlangıcı; dişler, dil, tükürük bezleri ve '
          'palatustan oluşur. Mekanik parçalama, tat alma ve konuşmada görev alır.',
      clinicalNotesTr:
          'Oral kavite skuamöz hücreli karsinomu sigara ve alkol ile ilişkilidir. '
          'Diş enfeksiyonları endokardit riskini artırabilir.',
      defaultCameraTarget: [0.0, 0.79, 0.05],
      cameraOrbit: [0.2, 1.3, 0.5],
    ),
  ];

  // ───────────────────────────── UROGENITAL ─────────────────────────────────
  static const List<OrganModel> _urogenital = [
    OrganModel(
      id: 'kidneys',
      nameTr: 'Böbrekler',
      nameLatin: 'Renes',
      nameEn: 'Kidneys',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: AppAssets.kidneyLeftMale,
      glbModelPathFemale: AppAssets.kidneyLeftFemale,
      meshNodeNames: [
        'VH_M_left_kidney',
        'VH_M_right_kidney',
        'VH_M_cortex_of_kidney_L',
        'VH_M_renal_medulla_L',
        'VH_M_renal_papilla_L',
      ],
      descriptionTr:
          'Retroperitoneal yerleşimli fasulye biçimli iki organ. Kanı filtreleyerek '
          'idrar üretir; sıvı-elektrolit dengesi, asit-baz dengesi ve kan basıncı '
          'düzenlenmesinde görev alır.',
      clinicalNotesTr:
          'Kronik böbrek hastalığı ilerleyici nefron kaybıdır. Renal kolik en sık '
          'üreter taşlarına bağlıdır; böbrek nakli son dönem hastalıkta tedavidir.',
      defaultCameraTarget: [0.075, 0.31, -0.02],
      cameraOrbit: [0.32, 1.25, 0.5],
    ),
    OrganModel(
      id: 'renal_pelvis',
      nameTr: 'Böbrek Havuzcuğu',
      nameLatin: 'Pelvis renalis',
      nameEn: 'Renal Pelvis',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: AppAssets.renalPelvisLeftMale,
      glbModelPathFemale: AppAssets.renalPelvisLeftFemale,
      meshNodeNames: ['VH_M_left_renal_pelvis', 'VH_M_right_renal_pelvis'],
      descriptionTr:
          'Böbrek sinüsünde idrarı toplayan huni biçimli boşluk. Major ve minor '
          'kalikslerden gelen idrarı üretere iletir.',
      clinicalNotesTr:
          'Pelviüreteral darlık hidronefroza yol açar. Üreteropelvik bileşke '
          'obstrüksiyonu çocukluk çağında sık saptanır.',
      defaultCameraTarget: [0.06, 0.31, -0.01],
      cameraOrbit: [0.24, 1.3, 0.5],
    ),
    OrganModel(
      id: 'ureters',
      nameTr: 'Üreterler',
      nameLatin: 'Ureteres',
      nameEn: 'Ureters',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: AppAssets.ureterLeftMale,
      glbModelPathFemale: AppAssets.ureterLeftFemale,
      meshNodeNames: ['VH_M_left_ureter', 'VH_M_right_ureter'],
      descriptionTr:
          'Böbrek havuzcuğunu mesaneye bağlayan 25-30 cm uzunluğunda kaslı '
          'kanallar. Peristaltik hareketle idrarı taşır.',
      clinicalNotesTr:
          'Üç fizyolojik daralma noktası taşların takılma yerleridir. Üreter '
          'yaralanması pelvik cerrahide en sık jinekolojik işlemlerde görülür.',
      defaultCameraTarget: [0.06, 0.22, 0.0],
      cameraOrbit: [0.4, 1.3, 0.5],
    ),
    OrganModel(
      id: 'urinary_bladder',
      nameTr: 'İdrar Kesesi',
      nameLatin: 'Vesica urinaria',
      nameEn: 'Urinary Bladder',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: AppAssets.urinaryBladderMale,
      glbModelPathFemale: AppAssets.urinaryBladderFemale,
      meshNodeNames: ['VH_M_urinary_bladder'],
      descriptionTr:
          'Pelviste yer alan, idrarı depolayan kaslı rezervuar. Detrüsör kası '
          'kasılarak idrarı üretraya yönlendirir.',
      clinicalNotesTr:
          'İdrar retansiyonu akut veya kronik olabilir. Mesane kanseri en sık '
          'sigara ile ilişkilidir ve ağrısız hematüriyle bulgu verir.',
      defaultCameraTarget: [0.0, 0.13, 0.03],
      cameraOrbit: [0.26, 1.25, 0.5],
    ),
    OrganModel(
      id: 'prostate',
      nameTr: 'Prostat',
      nameLatin: 'Prostata',
      nameEn: 'Prostate',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: AppAssets.prostateMale,
      glbModelPathFemale: '',
      meshNodeNames: ['VH_M_prostate'],
      descriptionTr:
          'Mesanenin altında, üretrayı çevreleyen ceviz büyüklüğünde bez. Seminal '
          'sıvının bir bölümünü üretir ve ejakülasyon sırasında salgılar.',
      clinicalNotesTr:
          'Benign prostat hiperplazisi alt üriner sistem semptomlarına yol açar. '
          'Prostat kanseri erkeklerde en sık kanser türüdür; PSA taraması '
          'tartışmalıdır.',
      defaultCameraTarget: [0.0, 0.12, 0.03],
      cameraOrbit: [0.2, 1.25, 0.5],
    ),
    OrganModel(
      id: 'uterus',
      nameTr: 'Rahim',
      nameLatin: 'Uterus',
      nameEn: 'Uterus',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: '',
      glbModelPathFemale: AppAssets.uterusFemale,
      meshNodeNames: ['VH_F_uterus'],
      descriptionTr:
          'Pelviste mesane ile rektum arasında yer alan armut biçimli kaslı organ. '
          'Döllenmiş yumurtanın yerleştiği ve fetüsün geliştiği yerdir.',
      clinicalNotesTr:
          'Miyomlar en sık benign pelvik tümördür. Serviks kanseri HPV ile '
          'ilişkilidir ve tarama programlarıyla önlenebilir.',
      defaultCameraTarget: [0.0, 0.16, 0.02],
      cameraOrbit: [0.24, 1.25, 0.5],
    ),
    OrganModel(
      id: 'ovaries',
      nameTr: 'Yumurtalıklar',
      nameLatin: 'Ovaria',
      nameEn: 'Ovaries',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: '',
      glbModelPathFemale: AppAssets.ovaryLeftFemale,
      meshNodeNames: ['VH_F_left_ovary', 'VH_F_right_ovary'],
      descriptionTr:
          'Uterusun iki yanında yer alan, oosit ve östrojen-progesteron üreten '
          'gonadlar. Over döngüsü menstrual siklusu yönetir.',
      clinicalNotesTr:
          'Over kanseri geç evrede tanınır; CA-125 takibi sınırlı duyarlılıktadır. '
          'Torsiyon akut pelvik ağrının cerrahi acilidir.',
      defaultCameraTarget: [0.06, 0.18, 0.02],
      cameraOrbit: [0.22, 1.3, 0.5],
    ),
    OrganModel(
      id: 'fallopian_tubes',
      nameTr: 'Fallop Tüpleri',
      nameLatin: 'Tubae uterinae',
      nameEn: 'Fallopian Tubes',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: '',
      glbModelPathFemale: AppAssets.fallopianTubeLeftFemale,
      meshNodeNames: [
        'VH_F_left_fallopian_tube',
        'VH_F_right_fallopian_tube',
      ],
      descriptionTr:
          'Overlerden uterus kavitesine uzanan kanallar. Döllenme genellikle '
          'ampulla bölgesinde gerçekleşir; silialar embriyoyu rahme taşır.',
      clinicalNotesTr:
          'Ektopik gebelik en sık ampullada yerleşir ve rüptürde hayatı tehdit '
          'eder. Tüp ligasyonu kalıcı kontrasepsiyon yöntemidir.',
      defaultCameraTarget: [0.05, 0.19, 0.02],
      cameraOrbit: [0.24, 1.3, 0.5],
    ),
    OrganModel(
      id: 'placenta',
      nameTr: 'Plasenta',
      nameLatin: 'Placenta',
      nameEn: 'Placenta',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: '',
      glbModelPathFemale: AppAssets.placentaFemale,
      meshNodeNames: ['VH_F_placenta'],
      descriptionTr:
          'Gebelikte uterus duvarına tutunan geçici organ. Maternal ve fetal kan '
          'arasında oksijen, besin ve atık değişimini sağlar.',
      clinicalNotesTr:
          'Plasenta previa ağrısız vajinal kanamaya yol açar. Preeklampsi '
          'plasental disfonksiyonla ilişkili maternal hipertansiyondur.',
      defaultCameraTarget: [0.0, 0.18, 0.02],
      cameraOrbit: [0.26, 1.3, 0.5],
    ),
    OrganModel(
      id: 'mammary_gland',
      nameTr: 'Meme Bezi',
      nameLatin: 'Glandula mammaria',
      nameEn: 'Mammary Gland',
      systemId: SystemIds.urogenital,
      systemNameTr: 'Üriner ve Üreme Sistemi',
      systemNameLatin: 'Systema urogenitale',
      glbModelPathMale: '',
      glbModelPathFemale: AppAssets.mammaryGlandLeftFemale,
      meshNodeNames: ['VH_F_left_mammary_gland'],
      descriptionTr:
          'Göğüs ön duvarında yer alan, süt üretiminden sorumlu apokrin bez. '
          'Duktuslar laktifer kanallar yoluyla meme başına açılır.',
      clinicalNotesTr:
          'Meme kanseri kadınlarda en sık kanserdir; kendi kendine muayene ve '
          'mamografi taramada kullanılır. Mastit emzirme döneminde sık görülür.',
      defaultCameraTarget: [0.1, 0.56, 0.1],
      cameraOrbit: [0.26, 1.25, 0.5],
    ),
  ];

  // ───────────────────────────── LYMPHATIC ──────────────────────────────────
  static const List<OrganModel> _lymphatic = [
    OrganModel(
      id: 'spleen',
      nameTr: 'Dalak',
      nameLatin: 'Splen',
      nameEn: 'Spleen',
      systemId: SystemIds.lymphatic,
      systemNameTr: 'Lenfatik ve İmmün Sistem',
      systemNameLatin: 'Systema lymphoideum',
      glbModelPathMale: AppAssets.spleenMale,
      glbModelPathFemale: AppAssets.spleenFemale,
      meshNodeNames: ['VH_M_spleen'],
      descriptionTr:
          'Sol üst kadranda, mide arkasında yer alan en büyük lenfoid organ. '
          'Kanı filtreler, yaşlı eritrositleri yıkar ve immün yanıtı başlatır.',
      clinicalNotesTr:
          'Travmada en sık yaralanan solid organdır; splenektomi sonrası '
          'kapsüllü bakterilere karşı aşı gereklidir. Splenomegali portal '
          'hipertansiyonun bulgusudur.',
      defaultCameraTarget: [0.09, 0.4, 0.01],
      cameraOrbit: [0.24, 1.3, 0.5],
    ),
    OrganModel(
      id: 'lymph_node',
      nameTr: 'Lenf Düğümü',
      nameLatin: 'Nodus lymphoideus',
      nameEn: 'Lymph Node',
      systemId: SystemIds.lymphatic,
      systemNameTr: 'Lenfatik ve İmmün Sistem',
      systemNameLatin: 'Systema lymphoideum',
      glbModelPathMale: AppAssets.lymphNodeMale,
      glbModelPathFemale: AppAssets.lymphNodeFemale,
      meshNodeNames: ['VH_M_lymph_node'],
      descriptionTr:
          'Lenf damarları boyunca yerleşmiş küçük filtre istasyonları. Antijen '
          'sunumu, lenfosit aktivasyonu ve lenf sıvısının temizlenmesinde görev '
          'alır.',
      clinicalNotesTr:
          'Reaktif lenfadenopati enfeksiyonlarda sık görülür. Sert, fikse ve '
          'ağrısız düğümler malignite açısından incelenmelidir.',
      defaultCameraTarget: [0.0, 0.4, 0.0],
      cameraOrbit: [0.3, 1.3, 0.5],
    ),
    OrganModel(
      id: 'thymus',
      nameTr: 'Timus',
      nameLatin: 'Thymus',
      nameEn: 'Thymus',
      systemId: SystemIds.lymphatic,
      systemNameTr: 'Lenfatik ve İmmün Sistem',
      systemNameLatin: 'Systema lymphoideum',
      glbModelPathMale: AppAssets.thymusMale,
      glbModelPathFemale: AppAssets.thymusFemale,
      meshNodeNames: ['VH_M_thymus'],
      descriptionTr:
          'Sternumun arkasında, üst mediastinumda yer alan lenfoid organ. T '
          'lenfositlerin olgunlaştığı yerdir; çocuklukta en büyük boyuttadır.',
      clinicalNotesTr:
          'Timoma myastenia gravis ile ilişkilidir. DiGeorge sendromunda timus '
          'hipoplazisi hücresel immün yetmezliğe yol açar.',
      defaultCameraTarget: [0.0, 0.6, 0.05],
      cameraOrbit: [0.22, 1.3, 0.5],
    ),
    OrganModel(
      id: 'palatine_tonsil',
      nameTr: 'Bademcik',
      nameLatin: 'Tonsilla palatina',
      nameEn: 'Palatine Tonsil',
      systemId: SystemIds.lymphatic,
      systemNameTr: 'Lenfatik ve İmmün Sistem',
      systemNameLatin: 'Systema lymphoideum',
      glbModelPathMale: AppAssets.palatineTonsilLeftMale,
      glbModelPathFemale: AppAssets.palatineTonsilLeftFemale,
      meshNodeNames: ['VH_M_left_palatine_tonsil'],
      descriptionTr:
          'Orofarenkste, palatoglossal ve palatofaringeal arklar arasında yer '
          'alan lenfoid doku. Solunum ve sindirim yoluyla giren patojenlere karşı '
          'ilk savunma hattıdır.',
      clinicalNotesTr:
          'Streptokok tonsilliti sık görülür; tekrarlayan vakalarda '
          'tonsillektomi düşünülür. Peritonsiller apse acil drenaj '
          'gerektirebilir.',
      defaultCameraTarget: [0.02, 0.79, 0.04],
      cameraOrbit: [0.16, 1.3, 0.5],
    ),
  ];

  // ─────────────────────────── INTEGUMENTARY ────────────────────────────────
  static const List<OrganModel> _integumentary = [
    OrganModel(
      id: 'skin',
      nameTr: 'Deri',
      nameLatin: 'Cutis',
      nameEn: 'Skin',
      systemId: SystemIds.integumentary,
      systemNameTr: 'Örtü (Deri) Sistemi',
      systemNameLatin: 'Integumentum commune',
      glbModelPathMale: AppAssets.skinMale,
      glbModelPathFemale: AppAssets.skinFemale,
      meshNodeNames: ['VH_M_skin', 'VH_F_skin'],
      descriptionTr:
          'Vücudun en büyük organı; epidemis, dermis ve deri altı dokusundan '
          'oluşur. Bariyer görevi görür, ısıyı düzenler ve dokunma duyusunu sağlar.',
      clinicalNotesTr:
          'Yanıklarda Wallace kuralı ile yüzey alanı hesaplanır. Basınç ülserleri '
          'immobil hastalarda sık görülür; melanom erken tanıda yüksek sağkalıma '
          'sahiptir.',
      defaultCameraTarget: [0.0, 0.45, 0.0],
      cameraOrbit: [1.1, 1.25, 0.6],
    ),
    OrganModel(
      id: 'adipose_tissue',
      nameTr: 'Yağ Dokusu',
      nameLatin: 'Textus adiposus',
      nameEn: 'Adipose Tissue',
      systemId: SystemIds.integumentary,
      systemNameTr: 'Örtü (Deri) Sistemi',
      systemNameLatin: 'Integumentum commune',
      glbModelPathMale: AppAssets.adiposeMale,
      glbModelPathFemale: AppAssets.adiposeFemale,
      meshNodeNames: ['VH_M_adipose', 'VH_F_adipose'],
      descriptionTr:
          'Enerji depolayan, organları yastıklayan ve yalıtım sağlayan bağ '
          'dokusu. Aynı zamanda leptin gibi hormonlar salgılayan endokrin bir '
          'organdır.',
      clinicalNotesTr:
          'Viseral obezite insülin direnci ve kardiyovasküler risk ile güçlü '
          'ilişkilidir. Liposuction kozmetik amaçla uygulanır ancak metabolik '
          'faydası sınırlıdır.',
      defaultCameraTarget: [0.0, 0.42, 0.0],
      cameraOrbit: [1.0, 1.25, 0.6],
    ),
  ];



  // ───────────────────────────── ACCESSORS ──────────────────────────────────
  static List<OrganModel> organsOfSystem(String systemId) =>
      organs.where((o) => o.systemId == systemId).toList();

  static OrganModel? byId(String id) {
    for (final organ in organs) {
      if (organ.id == id) return organ;
    }
    return null;
  }

  /// Finds the catalog entry that owns a picked 3D mesh name.
  static OrganModel? byMeshName(String meshName, {String? systemId}) {
    final target = AnatomyTerms.normalize(meshName);
    if (target.isEmpty) return null;
    for (final organ in organs) {
      if (systemId != null && organ.systemId != systemId) continue;
      for (final node in organ.meshNodeNames) {
        final normalizedNode = AnatomyTerms.normalize(node);
        if (normalizedNode == target ||
            normalizedNode.contains(target) ||
            target.contains(normalizedNode)) {
          return organ;
        }
      }
    }
    // Fall back to the terminology catalog so the info card still has a name.
    final term = AnatomyTerms.lookup(meshName);
    if (term == null) return null;
    final system = AnatomyTerms.systemById(term.systemId);
    return OrganModel(
      id: 'term:${AnatomyTerms.normalize(meshName)}',
      nameTr: term.tr,
      nameLatin: term.la,
      nameEn: term.en,
      systemId: system.id,
      systemNameTr: system.tr,
      systemNameLatin: system.la,
      meshNodeNames: [meshName],
      descriptionTr:
          'Bu yapı ${system.tr} (${system.la}) içinde yer alır. 3D modelde '
          'seçilen bölgenin ayrıntılı açıklaması sistem detay ekranında '
          'görüntülenir.',
      glbModelPathMale: '',
      glbModelPathFemale: '',
    );
  }

  /// Search across Turkish and Latin names.
  static List<OrganModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return organs;
    return organs.where((o) => o.searchableText.contains(q)).toList();
  }
}
