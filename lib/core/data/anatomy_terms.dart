/// Anatomical terminology (Terminologia Anatomica, TA2) for every structure
/// that can be picked in the 3D atlas.
///
/// Meshes come from two sources:
///  * `skeleton.glb` (Z-Anatomy export) uses plain English names such as
///    `left femur` or `eighth thoracic vertebra`.
///  * Human Reference Atlas (HRA) models use prefixed node names such as
///    `VH_M_left_cardiac_atrium` or `Allen_frontal_lobe_L`.
///
/// [AnatomyTerms.lookup] normalises both flavours and resolves Turkish, Latin
/// and English names plus the owning system.
library;

import 'anatomy_mesh_catalog.dart';

/// Identifiers of the ten unified anatomical systems of the atlas.
abstract class SystemIds {
  static const skeletal = 'skeletal';
  static const joints = 'joints';
  static const muscular = 'muscular';
  static const cardiovascular = 'cardiovascular';
  static const nervous = 'nervous';
  static const respiratory = 'respiratory';
  static const digestive = 'digestive';
  static const urogenital = 'urogenital';
  static const lymphatic = 'lymphatic';
  static const integumentary = 'integumentary';
}

/// Metadata for one anatomical system ("Systema ..." in TA2).
class SystemTerm {
  final String id;
  final String tr;
  final String la;
  final String en;

  const SystemTerm({
    required this.id,
    required this.tr,
    required this.la,
    required this.en,
  });
}

/// A single anatomical structure with its Turkish and Latin names.
class AnatomicalTerm {
  final String tr;
  final String la;
  final String en;

  /// One of [SystemIds].
  final String systemId;

  const AnatomicalTerm({
    required this.tr,
    required this.la,
    this.en = '',
    this.systemId = SystemIds.skeletal,
  });

  /// Display form used on info cards: `Os femoris (Femur)`.
  String get latinDisplay => la;

  AnatomicalTerm copyWith({String? tr, String? la, String? en, String? systemId}) {
    return AnatomicalTerm(
      tr: tr ?? this.tr,
      la: la ?? this.la,
      en: en ?? this.en,
      systemId: systemId ?? this.systemId,
    );
  }
}

/// Backwards-compatible alias: older screens called bone terms [BoneTerm].
typedef BoneTerm = AnatomicalTerm;

class AnatomyTerms {
  AnatomyTerms._();

  // ────────────────────────────── SYSTEMS ───────────────────────────────────
  static const List<SystemTerm> systems = [
    SystemTerm(
      id: SystemIds.skeletal,
      tr: 'İskelet Sistemi',
      la: 'Systema skeletale',
      en: 'Skeletal System',
    ),
    SystemTerm(
      id: SystemIds.joints,
      tr: 'Eklemler ve Bağlar',
      la: 'Systema articulare',
      en: 'Joints & Ligaments',
    ),
    SystemTerm(
      id: SystemIds.muscular,
      tr: 'Kas Sistemi',
      la: 'Systema musculare',
      en: 'Muscular System',
    ),
    SystemTerm(
      id: SystemIds.cardiovascular,
      tr: 'Kardiyovasküler Sistem',
      la: 'Systema cardiovasculare',
      en: 'Cardiovascular System',
    ),
    SystemTerm(
      id: SystemIds.nervous,
      tr: 'Sinir Sistemi',
      la: 'Systema nervosum',
      en: 'Nervous System',
    ),
    SystemTerm(
      id: SystemIds.respiratory,
      tr: 'Solunum Sistemi',
      la: 'Systema respiratorium',
      en: 'Respiratory System',
    ),
    SystemTerm(
      id: SystemIds.digestive,
      tr: 'Sindirim Sistemi',
      la: 'Systema digestorium',
      en: 'Digestive System',
    ),
    SystemTerm(
      id: SystemIds.urogenital,
      tr: 'Üriner ve Üreme Sistemi',
      la: 'Systema urogenitale',
      en: 'Urogenital System',
    ),
    SystemTerm(
      id: SystemIds.lymphatic,
      tr: 'Lenfatik ve İmmün Sistem',
      la: 'Systema lymphoideum',
      en: 'Lymphatic & Immune System',
    ),
    SystemTerm(
      id: SystemIds.integumentary,
      tr: 'Örtü (Deri) Sistemi',
      la: 'Integumentum commune',
      en: 'Integumentary System',
    ),
  ];

  static SystemTerm systemById(String id) {
    return systems.firstWhere(
      (s) => s.id == id,
      orElse: () => systems.first,
    );
  }

  static String systemNameTr(String id) => systemById(id).tr;
  static String systemNameLatin(String id) => systemById(id).la;

  // ───────────────────────────── HELPERS ────────────────────────────────────
  static AnatomicalTerm _t(String tr, String la, String system) =>
      AnatomicalTerm(tr: tr, la: la, systemId: system);

  static const List<String> _ordinals = [
    'first', 'second', 'third', 'fourth', 'fifth', 'sixth',
    'seventh', 'eighth', 'ninth', 'tenth', 'eleventh', 'twelfth',
  ];

  static const List<String> _roman = [
    'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII',
  ];

  static const List<String> _trOrdinals = [
    'Birinci', 'İkinci', 'Üçüncü', 'Dördüncü', 'Beşinci', 'Altıncı',
    'Yedinci', 'Sekizinci', 'Dokuzuncu', 'Onuncu', 'On birinci', 'On ikinci',
  ];

  // ───────────────────────────── CATALOG ────────────────────────────────────
  // Keys are normalised English mesh names (see [normalize]).
  static final Map<String, AnatomicalTerm> _catalog = {
    // ── Skeleton: bones (from skeleton.glb) ──────────────────────────────
    'atlas': _t('Atlas (birinci boyun omuru)', 'Atlas', SystemIds.skeletal),
    'axis': _t('Eksen (ikinci boyun omuru)', 'Axis', SystemIds.skeletal),
    'body of sternum':
        _t('Sternum gövdesi', 'Corpus sterni', SystemIds.skeletal),
    'calcaneus':
        _t('Kalkaneus (topuk kemiği)', 'Calcaneus', SystemIds.skeletal),
    'capitate': _t('Kapitat kemik', 'Os capitatum', SystemIds.skeletal),
    'cervical vertebra': _t(
        'Servikal omur (boyun omuru)', 'Vertebra cervicalis', SystemIds.skeletal),
    'clavicle':
        _t('Klavikula (köprücük kemiği)', 'Clavicula', SystemIds.skeletal),
    'cuboid bone': _t('Kübold kemik', 'Os cuboideum', SystemIds.skeletal),
    'ethmoid':
        _t('Etmoid (kalbursu kemik)', 'Os ethmoidale', SystemIds.skeletal),
    'femur': _t('Femur (uyluk kemiği)', 'Os femoris', SystemIds.skeletal),
    'fibula': _t('Fibula (kamış kemiği)', 'Fibula', SystemIds.skeletal),
    'frontal bone':
        _t('Frontal kemik (alın kemiği)', 'Os frontale', SystemIds.skeletal),
    'hamate': _t('Hamat (çengelli kemik)', 'Os hamatum', SystemIds.skeletal),
    'hip bone': _t('Kalça kemiği', 'Os coxae', SystemIds.skeletal),
    'humerus': _t('Humerus (kol kemiği)', 'Humerus', SystemIds.skeletal),
    'hyoid bone': _t('Hyoid (dil kemiği)', 'Os hyoideum', SystemIds.skeletal),
    'intermediate cuneiform bone': _t('Ara kuneiform kemik',
        'Os cuneiforme intermedium', SystemIds.skeletal),
    'lacrimal bone': _t(
        'Lakrimal (gözyaşı) kemiği', 'Os lacrimale', SystemIds.skeletal),
    'lateral cuneiform bone': _t('Yan kuneiform kemik',
        'Os cuneiforme laterale', SystemIds.skeletal),
    'lumbar vertebra': _t(
        'Lomber omur (bel omuru)', 'Vertebra lumbalis', SystemIds.skeletal),
    'lunate': _t('Lunatum (hilal kemik)', 'Os lunatum', SystemIds.skeletal),
    'mandible':
        _t('Mandibula (alt çene kemiği)', 'Mandibula', SystemIds.skeletal),
    'manubrium': _t('Manubrium (sternum üst parçası)', 'Manubrium sterni',
        SystemIds.skeletal),
    'maxilla':
        _t('Maksilla (üst çene kemiği)', 'Maxilla', SystemIds.skeletal),
    'medial cuneiform bone': _t('İç kuneiform kemik',
        'Os cuneiforme mediale', SystemIds.skeletal),
    'metacarpal bone': _t(
        'Metakarpal (el tarak) kemiği', 'Os metacarpi', SystemIds.skeletal),
    'metatarsal bone': _t(
        'Metatarsal (ayak tarak) kemiği', 'Os metatarsi', SystemIds.skeletal),
    'nasal bone':
        _t('Nazal (burun) kemiği', 'Os nasale', SystemIds.skeletal),
    'navicular bone': _t('Naviküler (kayık) kemik', 'Os naviculare',
        SystemIds.skeletal),
    'occipital bone': _t(
        'Oksipital (art kafa) kemiği', 'Os occipitale', SystemIds.skeletal),
    'palatine bone':
        _t('Palatin (damak) kemiği', 'Os palatinum', SystemIds.skeletal),
    'parietal bone':
        _t('Parietal (yan kafa) kemiği', 'Os parietale', SystemIds.skeletal),
    'patella': _t('Patella (diz kapağı)', 'Patella', SystemIds.skeletal),
    'phalanx': _t('Falanks (parmak kemiği)', 'Phalanx', SystemIds.skeletal),
    'pisiform':
        _t('Pisiform (bezelye) kemik', 'Os pisiforme', SystemIds.skeletal),
    'radius': _t('Radius (döner kemik)', 'Radius', SystemIds.skeletal),
    'rib': _t('Kaburga', 'Costa', SystemIds.skeletal),
    'scaphoid':
        _t('Skafoid (kayık) kemik', 'Os scaphoideum', SystemIds.skeletal),
    'scapula':
        _t('Skapula (kürek kemiği)', 'Scapula', SystemIds.skeletal),
    'sesamoid bone':
        _t('Sesamoid kemik', 'Os sesamoideum', SystemIds.skeletal),
    'sphenoid bone':
        _t('Sfenoid (temel) kemik', 'Os sphenoideum', SystemIds.skeletal),
    'talus': _t('Talus (aşık kemiği)', 'Talus', SystemIds.skeletal),
    'temporal bone':
        _t('Temporal (şakak) kemiği', 'Os temporale', SystemIds.skeletal),
    'thoracic vertebra': _t(
        'Torasik omur (göğüs omuru)', 'Vertebra thoracica', SystemIds.skeletal),
    'tibia': _t('Tibia (kaval kemiği)', 'Tibia', SystemIds.skeletal),
    'trapezium':
        _t('Trapezium (yamuk) kemik', 'Os trapezium', SystemIds.skeletal),
    'trapezoid':
        _t('Trapezoid (yamukçuk) kemik', 'Os trapezoideum', SystemIds.skeletal),
    'ulna': _t('Ulna (dirsek kemiği)', 'Ulna', SystemIds.skeletal),
    'vomer': _t('Vomer (saban kemiği)', 'Vomer', SystemIds.skeletal),
    'xiphoid process':
        _t('Ksifoid çıkıntı', 'Processus xiphoideus', SystemIds.skeletal),
    'zygomatic bone': _t(
        'Zigomatik (elmacık) kemiği', 'Os zygomaticum', SystemIds.skeletal),
    'sternum': _t('Göğüs kemiği', 'Sternum', SystemIds.skeletal),
    'pelvis': _t('Leğen kemiği', 'Pelvis ossea', SystemIds.skeletal),
    'skeleton': _t('İskelet', 'Systema skeletale', SystemIds.skeletal),
    'intervertebral disk': _t(
        'Omurlar arası disk', 'Discus intervertebralis', SystemIds.skeletal),
    'knee': _t('Diz eklemi', 'Articulatio genus', SystemIds.skeletal),
    'cranium': _t('Kafatası', 'Cranium', SystemIds.skeletal),
    'vertebrae': _t('Omurlar', 'Vertebrae', SystemIds.skeletal),
    'vertebral column': _t('Omurga', 'Columna vertebralis', SystemIds.skeletal),
    'costal cartilage':
        _t('Kaburga kıkırdağı', 'Cartilago costalis', SystemIds.skeletal),

    // ── Cardiovascular ───────────────────────────────────────────────────
    'heart': _t('Kalp', 'Cor', SystemIds.cardiovascular),
    'blood vasculature': _t(
        'Kan damar ağı', 'Vasa sanguinea', SystemIds.cardiovascular),
    'aorta':
        _t('Aort', 'Aorta', SystemIds.cardiovascular).copyWith(en: 'Aorta'),
    'vena cava':
        _t('Vena kava (ana toplardamar)', 'Vena cava', SystemIds.cardiovascular),
    'pulmonary trunk':
        _t('Pulmoner trunkus', 'Truncus pulmonalis', SystemIds.cardiovascular),
    'pulmonary artery': _t(
        'Pulmoner arter', 'Arteria pulmonalis', SystemIds.cardiovascular),
    'pulmonary vein': _t(
        'Pulmoner ven', 'Vena pulmonalis', SystemIds.cardiovascular),
    'left cardiac atrium': _t(
        'Sol kulakçık', 'Atrium sinistrum', SystemIds.cardiovascular),
    'right cardiac atrium': _t(
        'Sağ kulakçık', 'Atrium dextrum', SystemIds.cardiovascular),
    'heart left ventricle': _t(
        'Sol karıncık', 'Ventriculus sinister', SystemIds.cardiovascular),
    'heart right ventricle': _t(
        'Sağ karıncık', 'Ventriculus dexter', SystemIds.cardiovascular),
    'interventricular septum': _t(
        'Karıncıklar arası septum', 'Septum interventriculare',
        SystemIds.cardiovascular),
    'mitral valve': _t(
        'Mitral kapak', 'Valva mitralis', SystemIds.cardiovascular),
    'tricuspid valve': _t(
        'Triküspit kapak', 'Valva tricuspidalis', SystemIds.cardiovascular),
    'aortic valve': _t(
        'Aort kapağı', 'Valva aortae', SystemIds.cardiovascular),
    'pulmonary valve': _t(
        'Pulmoner kapak', 'Valva trunci pulmonalis', SystemIds.cardiovascular),
    'heart valve': _t(
        'Kalp kapakları', 'Valvae cordis', SystemIds.cardiovascular),
    'cardiac chamber': _t(
        'Kalp odacıkları', 'Cavitas cordis', SystemIds.cardiovascular),
    'papillary muscle of heart': _t(
        'Kalp papiller kası', 'Musculus papillaris cordis',
        SystemIds.cardiovascular),
    'pericardium':
        _t('Perikard (kalp zarı)', 'Pericardium', SystemIds.cardiovascular),
    'coronary artery': _t(
        'Koroner arter', 'Arteria coronaria', SystemIds.cardiovascular),
    'artery': _t('Atardamar', 'Arteria', SystemIds.cardiovascular),
    'vein': _t('Toplardamar', 'Vena', SystemIds.cardiovascular),
    'capillary': _t('Kılcal damar', 'Vas capillare', SystemIds.cardiovascular),

    // ── Respiratory ──────────────────────────────────────────────────────
    'respiratory system': _t(
        'Solunum sistemi', 'Systema respiratorium', SystemIds.respiratory),
    'lungs': _t('Akciğerler', 'Pulmones', SystemIds.respiratory),
    'lungs left':
        _t('Sol akciğer', 'Pulmo sinister', SystemIds.respiratory),
    'lungs right':
        _t('Sağ akciğer', 'Pulmo dexter', SystemIds.respiratory),
    'left lung': _t('Sol akciğer', 'Pulmo sinister', SystemIds.respiratory),
    'right lung': _t('Sağ akciğer', 'Pulmo dexter', SystemIds.respiratory),
    'lungs left upper lobe': _t(
        'Sol akciğer üst lobu', 'Lobus superior pulmonis sinistri',
        SystemIds.respiratory),
    'lungs left lower lobe': _t(
        'Sol akciğer alt lobu', 'Lobus inferior pulmonis sinistri',
        SystemIds.respiratory),
    'lungs right upper lobe': _t(
        'Sağ akciğer üst lobu', 'Lobus superior pulmonis dextri',
        SystemIds.respiratory),
    'lungs right middle lobe': _t(
        'Sağ akciğer orta lobu', 'Lobus medius pulmonis dextri',
        SystemIds.respiratory),
    'lungs right lower lobe': _t(
        'Sağ akciğer alt lobu', 'Lobus inferior pulmonis dextri',
        SystemIds.respiratory),
    'hilum':
        _t('Akciğer hilusu', 'Hilum pulmonis', SystemIds.respiratory),
    'trachea':
        _t('Soluk borusu', 'Trachea', SystemIds.respiratory),
    'main bronchus':
        _t('Ana bronş', 'Bronchus principalis', SystemIds.respiratory),
    'larynx': _t('Gırtlak', 'Larynx', SystemIds.respiratory),
    'pleura': _t('Akciğer zarı', 'Pleura', SystemIds.respiratory),
    'alveolus': _t('Alveol', 'Alveolus pulmonis', SystemIds.respiratory),
    'diaphragm': _t('Diyafram', 'Diaphragma', SystemIds.muscular),

    // ── Digestive ────────────────────────────────────────────────────────
    'liver': _t('Karaciğer', 'Hepar', SystemIds.digestive),
    'liver capsule': _t(
        'Karaciğer kapsülü', 'Capsula fibrosa hepatis', SystemIds.digestive),
    'diaphragmatic surface': _t(
        'Diyafragmatik yüz', 'Facies diaphragmatica', SystemIds.digestive),
    'porta hepatis':
        _t('Karaciğer kapısı', 'Porta hepatis', SystemIds.digestive),
    'pancreas': _t('Pankreas', 'Pancreas', SystemIds.digestive),
    'small intestine':
        _t('İnce bağırsak', 'Intestinum tenue', SystemIds.digestive),
    'large intestine': _t(
        'Kalın bağırsak', 'Intestinum crassum', SystemIds.digestive),
    'duodenum': _t('On ikiparmak bağırsağı', 'Duodenum', SystemIds.digestive),
    'jejunum': _t('Boş bağırsak', 'Jejunum', SystemIds.digestive),
    'ileum': _t('Kıvrım bağırsak', 'Ileum', SystemIds.digestive),
    'ileum terminal': _t(
        'Terminal ileum', 'Ileum terminale', SystemIds.digestive),
    'duodenal ampulla': _t(
        'Duodenal ampulla', 'Ampulla duodeni', SystemIds.digestive),
    'colon': _t('Kolon', 'Colon', SystemIds.digestive),
    'ascending colon':
        _t('Çıkan kolon', 'Colon ascendens', SystemIds.digestive),
    'descending colon':
        _t('İnen kolon', 'Colon descendens', SystemIds.digestive),
    'transverse colon':
        _t('Yatay kolon', 'Colon transversum', SystemIds.digestive),
    'sigmoid colon':
        _t('Sigmoid kolon', 'Colon sigmoideum', SystemIds.digestive),
    'caecum': _t('Kör bağırsak', 'Caecum', SystemIds.digestive),
    'rectum': _t('Rektum', 'Rectum', SystemIds.digestive),
    'vermiform appendix':
        _t('Apandis', 'Appendix vermiformis', SystemIds.digestive),
    'ileocecal valve':
        _t('İleçekal kapak', 'Valva ileocaecalis', SystemIds.digestive),
    'hepatic flexure of colon': _t(
        'Kolonun hepatik fleksürü', 'Flexura coli dextra', SystemIds.digestive),
    'splenic flexure of colon': _t(
        'Kolonun splenik fleksürü', 'Flexura coli sinistra',
        SystemIds.digestive),
    'omentum': _t('Omentum', 'Omentum', SystemIds.digestive),
    'epiploic appendage': _t(
        'Epiploik apandis', 'Appendices epiploicae', SystemIds.digestive),
    'gallbladder': _t('Safra kesesi', 'Vesica biliaris', SystemIds.digestive),
    'stomach': _t('Mide', 'Gaster', SystemIds.digestive),
    'esophagus': _t('Yemek borusu', 'Oesophagus', SystemIds.digestive),
    'mouth': _t('Ağız', 'Cavitas oris', SystemIds.digestive),
    'tongue': _t('Dil', 'Lingua', SystemIds.digestive),
    'tooth': _t('Diş', 'Dens', SystemIds.digestive),
    'palate': _t('Damak', 'Palatum', SystemIds.digestive),

    // ── Urogenital ───────────────────────────────────────────────────────
    'kidney': _t('Böbrek', 'Ren', SystemIds.urogenital),
    'left kidney': _t('Sol böbrek', 'Ren sinister', SystemIds.urogenital),
    'right kidney': _t('Sağ böbrek', 'Ren dexter', SystemIds.urogenital),
    'cortex of kidney': _t(
        'Böbrek korteksi', 'Cortex renalis', SystemIds.urogenital),
    'outer cortex of kidney': _t(
        'Böbrek dış korteksi', 'Cortex renalis externa', SystemIds.urogenital),
    'renal medulla':
        _t('Böbrek medullası', 'Medulla renalis', SystemIds.urogenital),
    'renal column': _t(
        'Böbrek kolonu', 'Columnae renales', SystemIds.urogenital),
    'renal papilla':
        _t('Böbrek papillası', 'Papilla renalis', SystemIds.urogenital),
    'hilum of kidney': _t(
        'Böbrek hilusu', 'Hilum renale', SystemIds.urogenital),
    'kidney capsule': _t(
        'Böbrek kapsülü', 'Capsula fibrosa renis', SystemIds.urogenital),
    'renal pelvis':
        _t('Böbrek havuzcuğu', 'Pelvis renalis', SystemIds.urogenital),
    'ureter': _t('İdrar borusu', 'Ureter', SystemIds.urogenital),
    'urinary bladder':
        _t('İdrar kesesi', 'Vesica urinaria', SystemIds.urogenital),
    'urethra': _t('İdrar kanalı', 'Urethra', SystemIds.urogenital),
    'prostate':
        _t('Prostat', 'Prostata', SystemIds.urogenital),
    'uterus': _t('Rahim', 'Uterus', SystemIds.urogenital),
    'ovary': _t('Yumurtalık', 'Ovarium', SystemIds.urogenital),
    'fallopian tube':
        _t('Fallop tüpü', 'Tuba uterina', SystemIds.urogenital),
    'placenta':
        _t('Plasenta', 'Placenta', SystemIds.urogenital),
    'mammary gland':
        _t('Meme bezi', 'Glandula mammaria', SystemIds.urogenital),
    'adrenal gland':
        _t('Böbrek üstü bezi', 'Glandula suprarenalis', SystemIds.urogenital),

    // ── Nervous ──────────────────────────────────────────────────────────
    'brain': _t('Beyin', 'Encephalon', SystemIds.nervous),
    'encephalon': _t('Beyin', 'Encephalon', SystemIds.nervous),
    'cerebrum': _t('Beyin (serebrum)', 'Cerebrum', SystemIds.nervous),
    'cerebral hemisphere':
        _t('Beyin yarım küresi', 'Hemispherium cerebri', SystemIds.nervous),
    'cerebral cortex':
        _t('Beyin korteksi', 'Cortex cerebri', SystemIds.nervous),
    'frontal lobe': _t('Frontal lob', 'Lobus frontalis', SystemIds.nervous),
    'parietal lobe': _t('Parietal lob', 'Lobus parietalis', SystemIds.nervous),
    'temporal lobe': _t('Temporal lob', 'Lobus temporalis', SystemIds.nervous),
    'occipital lobe': _t('Oksipital lob', 'Lobus occipitalis', SystemIds.nervous),
    'insula': _t('İnsula', 'Insula', SystemIds.nervous),
    'limbic lobe': _t('Limbik lob', 'Lobus limbicus', SystemIds.nervous),
    'cerebellum': _t('Beyincik', 'Cerebellum', SystemIds.nervous),
    'brainstem': _t('Beyin sapı', 'Truncus encephali', SystemIds.nervous),
    'midbrain': _t('Orta beyin', 'Mesencephalon', SystemIds.nervous),
    'pons': _t('Pons', 'Pons', SystemIds.nervous),
    'medulla oblongata':
        _t('Omurilik soğanı', 'Medulla oblongata', SystemIds.nervous),
    'thalamus': _t('Talamus', 'Thalamus', SystemIds.nervous),
    'hypothalamus': _t('Hipotalamus', 'Hypothalamus', SystemIds.nervous),
    'hippocampus': _t('Hipokampus', 'Hippocampus', SystemIds.nervous),
    'amygdaloid complex':
        _t('Amigdala', 'Corpus amygdaloideum', SystemIds.nervous),
    'amygdala': _t('Amigdala', 'Corpus amygdaloideum', SystemIds.nervous),
    'corpus callosum':
        _t('Korpus kallozum', 'Corpus callosum', SystemIds.nervous),
    'caudate': _t('Kaudat çekirdek', 'Nucleus caudatus', SystemIds.nervous),
    'putamen': _t('Putamen', 'Putamen', SystemIds.nervous),
    'globus pallidus':
        _t('Globus pallidus', 'Globus pallidus', SystemIds.nervous),
    'claustrum': _t('Klostrum', 'Claustrum', SystemIds.nervous),
    'nucleus accumbens':
        _t('Nukleus akumbens', 'Nucleus accumbens', SystemIds.nervous),
    'olfactory bulb':
        _t('Koku soğancığı', 'Bulbus olfactorius', SystemIds.nervous),
    'optic nerve': _t('Görme siniri', 'Nervus opticus', SystemIds.nervous),
    'spinal cord': _t('Omurilik', 'Medulla spinalis', SystemIds.nervous),
    'spinal nerve': _t('Omurilik siniri', 'Nervus spinalis', SystemIds.nervous),
    'nerve': _t('Sinir', 'Nervus', SystemIds.nervous),
    'pineal gland': _t('Epifiz bezi', 'Glandula pinealis', SystemIds.nervous),
    'pituitary gland':
        _t('Hipofiz bezi', 'Hypophysis', SystemIds.nervous),
    'ventricle of brain': _t(
        'Beyin karıncığı', 'Ventriculus cerebri', SystemIds.nervous),
    'choroid plexus': _t('Koroid pleksus', 'Plexus choroideus',
        SystemIds.nervous),

    // ── Lymphatic / immune ───────────────────────────────────────────────
    'spleen': _t('Dalak', 'Splen', SystemIds.lymphatic),
    'lymph node': _t('Lenf düğümü', 'Nodus lymphoideus', SystemIds.lymphatic),
    'thymus': _t('Timus', 'Thymus', SystemIds.lymphatic),
    'palatine tonsil':
        _t('Bademcik', 'Tonsilla palatina', SystemIds.lymphatic),
    'bone marrow': _t('Kemik iliği', 'Medulla ossium', SystemIds.lymphatic),
    'lymphatic vessel':
        _t('Lenf damarı', 'Vas lymphaticum', SystemIds.lymphatic),

    // ── Integumentary ────────────────────────────────────────────────────
    'skin': _t('Deri', 'Cutis', SystemIds.integumentary),
    'adipose': _t('Yağ dokusu', 'Textus adiposus', SystemIds.integumentary),
    'dermis': _t('Dermis', 'Dermis', SystemIds.integumentary),
    'epidermis': _t('Epidermis', 'Epidermis', SystemIds.integumentary),
    'subcutaneous tissue': _t(
        'Deri altı doku', 'Tela subcutanea', SystemIds.integumentary),
    'hair': _t('Kıl', 'Pilus', SystemIds.integumentary),
    'nail': _t('Tırnak', 'Unguis', SystemIds.integumentary),
    'sweat gland':
        _t('Ter bezi', 'Glandula sudorifera', SystemIds.integumentary),

    // ── Muscles (TA2: Musculus ...) ──────────────────────────────────────
    'musculus pectoralis major':
        _t('Büyük göğüs kası', 'Musculus pectoralis major', SystemIds.muscular),
    'musculus pectoralis minor':
        _t('Küçük göğüs kası', 'Musculus pectoralis minor', SystemIds.muscular),
    'musculus biceps brachii':
        _t('İki başlı kol kası', 'Musculus biceps brachii', SystemIds.muscular),
    'musculus triceps brachii': _t(
        'Üç başlı kol kası', 'Musculus triceps brachii', SystemIds.muscular),
    'musculus deltoideus':
        _t('Omuz kası', 'Musculus deltoideus', SystemIds.muscular),
    'musculus trapezius':
        _t('Trapez kası', 'Musculus trapezius', SystemIds.muscular),
    'musculus latissimus dorsi':
        _t('Geniş sırt kası', 'Musculus latissimus dorsi', SystemIds.muscular),
    'musculus rectus abdominis': _t(
        'Karın düz kası', 'Musculus rectus abdominis', SystemIds.muscular),
    'musculus obliquus externus abdominis': _t(
        'Dış karın oblik kası', 'Musculus obliquus externus abdominis',
        SystemIds.muscular),
    'musculus rectus femoris':
        _t('Uyluk düz kası', 'Musculus rectus femoris', SystemIds.muscular),
    'musculus quadriceps femoris': _t('Dört başlı uyluk kası',
        'Musculus quadriceps femoris', SystemIds.muscular),
    'musculus biceps femoris': _t(
        'İki başlı uyluk kası', 'Musculus biceps femoris', SystemIds.muscular),
    'musculus gluteus maximus':
        _t('Büyük kalça kası', 'Musculus gluteus maximus', SystemIds.muscular),
    'musculus gastrocnemius':
        _t('Baldır ikiz kası', 'Musculus gastrocnemius', SystemIds.muscular),
    'musculus soleus':
        _t('Baldır kası', 'Musculus soleus', SystemIds.muscular),
    'musculus tibialis anterior':
        _t('Ön kaval kası', 'Musculus tibialis anterior', SystemIds.muscular),
    'musculus sternocleidomastoideus': _t(
        'Sternokleidomastoid kas', 'Musculus sternocleidomastoideus',
        SystemIds.muscular),
    'musculus masseter':
        _t('Çiğneme kası', 'Musculus masseter', SystemIds.muscular),
    'musculus temporalis':
        _t('Şakak kası', 'Musculus temporalis', SystemIds.muscular),
    'musculus orbicularis oculi':
        _t('Göz çevresi kası', 'Musculus orbicularis oculi', SystemIds.muscular),
    'musculus iliopsoas':
        _t('Kalça-bel kası', 'Musculus iliopsoas', SystemIds.muscular),
    'musculus serratus anterior':
        _t('Ön testere kası', 'Musculus serratus anterior', SystemIds.muscular),
    'musculus intercostales':
        _t('Kaburgalar arası kaslar', 'Musculi intercostales',
        SystemIds.muscular),
    'musculus ciliary':
        _t('Kirpik kası', 'Musculus ciliaris', SystemIds.muscular),
    'ciliary muscle':
        _t('Kirpik kası', 'Musculus ciliaris', SystemIds.muscular),
    'papillary muscle':
        _t('Papiller kas', 'Musculus papillaris', SystemIds.muscular),
  };

  // ─────────────────────────── NORMALISATION ────────────────────────────────
  /// Normalises a mesh/node name coming out of three.js (or a data file).
  ///
  /// `VH_M_left_cardiac_atrium` → `left cardiac atrium`
  /// `Allen_frontal_lobe_L`    → `left frontal lobe`
  static String normalize(String raw) {
    var s = raw.trim().toLowerCase();
    for (final prefix in const ['vh_m_', 'vh_f_', 'allen_']) {
      if (s.startsWith(prefix)) s = s.substring(prefix.length);
    }
    s = s.replaceFirst(RegExp(r'\.\d{3}$'), '');
    var sidePrefix = '';
    final dotSide = RegExp(r'^(.*)\.(l|r)$').firstMatch(s);
    if (dotSide != null) {
      sidePrefix = dotSide.group(2) == 'l' ? 'left ' : 'right ';
      s = dotSide.group(1)!;
    }
    s = s.replaceAll(RegExp(r'[()]'), ' ');
    s = s.replaceAll(RegExp(r'[_\-]+'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceFirst(RegExp(r'\.+$'), '').trim();
    if (sidePrefix.isEmpty) {
      final side = RegExp(r'^(.*) ([lr])$').firstMatch(s);
      if (side != null) {
        sidePrefix = side.group(2) == 'l' ? 'left ' : 'right ';
        s = side.group(1)!;
      }
    }
    return '$sidePrefix$s'.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Removes a leading side word and returns it (`left femur` → `(left, femur)`).
  static (String?, String) _splitSide(String name) {
    if (name.startsWith('left ')) return ('left', name.substring(5));
    if (name.startsWith('right ')) return ('right', name.substring(6));
    return (null, name);
  }

  /// Resolves tr/en/la + system for a mesh name. Returns `null` only for an
  /// empty name; unknown structures fall back to a cleaned-up label so the UI
  /// always has something meaningful to display.
  static AnatomicalTerm? lookup(String meshName) {
    final normalized = normalize(meshName);
    if (normalized.isEmpty) return null;

    if (normalized == 'skeleton') {
      return _catalog['skeleton'];
    }

    // Distal/middle/proximal phalanx of the ... → phalanx.
    final parts = normalized.split(' ');
    if (parts.length >= 2 && parts[1] == 'phalanx') {
      return _catalog['phalanx'];
    }

    // Exact match — generated Z-Anatomy TA2 catalog (incl. 100% curated vessels)
    // first, then hand-authored canonical terms.
    var term = _generated[normalized] ?? _catalog[normalized];
    if (term != null) return _withEnglish(term, normalized);

    // Side-prefixed match: "left femur" -> "femur".
    final (side, base) = _splitSide(normalized);
    term = _catalog[base];
    if (term != null) {
      if (side == null) return _withEnglish(term, base);
      return _withEnglish(
        AnatomicalTerm(
          tr: '${side == 'left' ? 'Sol' : 'Sağ'} ${_lowerFirst(term.tr)}',
          la: '${term.la} ${side == 'left' ? 'sinister' : 'dexter'}',
          systemId: term.systemId,
        ),
        normalized,
      );
    }

    // Plural/singular pairs ("lungs" -> "lung").
    final singular = base.endsWith('s') ? base.substring(0, base.length - 1) : null;
    if (singular != null && _catalog.containsKey(singular)) {
      final t = _catalog[singular]!;
      return _withEnglish(t, normalized);
    }

    // Numbered structures: ribs, vertebrae, spinal-cord segments, metatarsals.
    final numbered = _numbered(normalized, side, base);
    if (numbered != null) return numbered;

    // Generic secondary pattern: "<side> ... of <organ>".
    if (base.contains(' of ')) {
      final owner = base.split(' of ').last;
      final ownerTerm = _catalog[owner] ?? _catalog[normalize(owner)];
      if (ownerTerm != null) {
        return _compose(normalized, ownerTerm.systemId);
      }
    }

    // Compositional fallback (token translation + heuristics).
    return _compose(normalized, _guessSystem(normalized));
  }

  /// Convenience wrapper that never returns null.
  static AnatomicalTerm resolve(String meshName) {
    return lookup(meshName) ??
        AnatomicalTerm(
          tr: 'Bilinmeyen yapı',
          la: 'Structura incognita',
          en: meshName,
          systemId: SystemIds.skeletal,
        );
  }

  /// Resolves the owning system for a mesh name.
  static SystemTerm systemOf(String meshName) {
    return systemById(resolve(meshName).systemId);
  }

  static AnatomicalTerm _withEnglish(AnatomicalTerm term, String english) {
    return AnatomicalTerm(
      tr: term.tr,
      la: term.la,
      en: _titleCase(english),
      systemId: term.systemId,
    );
  }

  static AnatomicalTerm? _numbered(
      String normalized, String? side, String base) {
    final tokens = base.split(' ');
    if (tokens.isEmpty) return null;

    final ordinalIndex = _ordinals.indexOf(tokens.first);
    if (ordinalIndex < 0) return null;

    final rest = tokens.sublist(1).join(' ');
    final num = _roman[ordinalIndex];
    final trNum = _trOrdinals[ordinalIndex];

    if (rest == 'rib') {
      return AnatomicalTerm(
        tr: '$trNum. kaburga${side == null ? '' : side == 'left' ? ' (sol)' : ' (sağ)'}',
        la: 'Costa $num',
        en: '$trNum rib',
        systemId: SystemIds.skeletal,
      );
    }
    if (rest.endsWith('vertebra')) {
      final region = rest.replaceAll(' vertebra', '');
      final laRegion = switch (region) {
        'cervical' => 'cervicalis',
        'thoracic' => 'thoracica',
        'lumbar' => 'lumbalis',
        _ => region,
      };
      return AnatomicalTerm(
        tr: '$trNum. ${_trRegion(region)} omur',
        la: 'Vertebra $laRegion $num',
        en: '$trNum $region vertebra',
        systemId: SystemIds.skeletal,
      );
    }
    if (rest.endsWith('metacarpal bone')) {
      return AnatomicalTerm(
        tr: '$trNum. metakarpal kemik',
        la: 'Os metacarpi $num',
        systemId: SystemIds.skeletal,
      );
    }
    if (rest.endsWith('metatarsal bone')) {
      return AnatomicalTerm(
        tr: '$trNum. metatarsal kemik',
        la: 'Os metatarsi $num',
        systemId: SystemIds.skeletal,
      );
    }
    if (rest.endsWith('spinal cord segment')) {
      final region = rest.replaceAll(' spinal cord segment', '');
      return AnatomicalTerm(
        tr: '$trNum. ${_trRegion(region)} omurilik segmenti',
        la: 'Segmentum ${_laRegion(region)} medullae spinalis $num',
        en: '$trNum $region spinal cord segment',
        systemId: SystemIds.nervous,
      );
    }
    // Halves ("first left ...") are rare; keep the generic fallback.
    return null;
  }

  static String _trRegion(String region) => switch (region) {
        'cervical' => 'servikal',
        'thoracic' => 'torasik',
        'lumbar' => 'lomber',
        'sacral' => 'sakral',
        _ => region,
      };

  static String _laRegion(String region) => switch (region) {
        'cervical' => 'cervicale',
        'thoracic' => 'thoracicum',
        'lumbar' => 'lumbale',
        'sacral' => 'sacrale',
        _ => region,
      };

  /// Word-level TR/LA translations used to describe meshes that are not in the
  /// curated catalog (e.g. deep brain nuclei exported by the Allen atlas).
  static const Map<String, (String, String)> _tokens = {
    'anterior': ('ön', 'anterius'),
    'posterior': ('arka', 'posterius'),
    'superior': ('üst', 'superius'),
    'inferior': ('alt', 'inferius'),
    'medial': ('medial', 'medialis'),
    'lateral': ('lateral', 'lateralis'),
    'basal': ('bazal', 'basalis'),
    'central': ('santral', 'centralis'),
    'superficial': ('yüzeysel', 'superficialis'),
    'deep': ('derin', 'profundus'),
    'dorsal': ('dorsal', 'dorsalis'),
    'ventral': ('ventral', 'ventralis'),
    'left': ('sol', 'sinister'),
    'right': ('sağ', 'dexter'),
    'lobe': ('lob', 'lobus'),
    'segment': ('segment', 'segmentum'),
    'cortex': ('korteks', 'cortex'),
    'nucleus': ('çekirdek', 'nucleus'),
    'nerve': ('sinir', 'nervus'),
    'artery': ('atardamar', 'arteria'),
    'vein': ('toplardamar', 'vena'),
    'muscle': ('kas', 'musculus'),
    'musculus': ('kas', 'musculus'),
    'ligament': ('bağ', 'ligamentum'),
    'capsule': ('kapsül', 'capsula'),
    'valve': ('kapak', 'valva'),
    'chamber': ('odacık', 'cavitas'),
    'gland': ('bez', 'glandula'),
    'duct': ('kanal', 'ductus'),
    'bone': ('kemik', 'os'),
    'cartilage': ('kıkırdak', 'cartilago'),
    'joint': ('eklem', 'articulatio'),
    'membrane': ('zar', 'membrana'),
    'sinus': ('sinüs', 'sinus'),
    'area': ('alan', 'area'),
    'region': ('bölge', 'regio'),
    'tract': ('yolak', 'tractus'),
    'fissure': ('yarık', 'fissura'),
    'sulcus': ('oluk', 'sulcus'),
    'gyrus': ('kıvrım', 'gyrus'),
    'peduncle': ('sap', 'pedunculus'),
    'body': ('gövde', 'corpus'),
    'head': ('baş', 'caput'),
    'neck': ('boyun', 'collum'),
    'tail': ('kuyruk', 'cauda'),
    'root': ('kök', 'radix'),
    'branch': ('dal', 'ramus'),
    'hilum': ('hilus', 'hilum'),
    'papilla': ('papilla', 'papilla'),
    'medulla': ('medulla', 'medulla'),
    'plexus': ('pleksus', 'plexus'),
    'ganglion': ('ganglion', 'ganglion'),
    'ventricle': ('karıncık', 'ventriculus'),
    'atrium': ('kulakçık', 'atrium'),
    'septum': ('septum', 'septum'),
    'skin': ('deri', 'cutis'),
    'adipose': ('yağ', 'adiposus'),
  };

  static AnatomicalTerm _compose(String normalized, String systemId) {
    final (_, base) = _splitSide(normalized);
    final words = base
        .split(' ')
        .where((w) => w.isNotEmpty && !RegExp(r'^\d+$').hasMatch(w))
        .toList();
    final trWords = <String>[];
    final laWords = <String>[];
    for (final w in words) {
      final hit = _tokens[w];
      if (hit != null) {
        trWords.add(hit.$1);
        laWords.add(hit.$2);
      } else {
        trWords.add(w);
        laWords.add(w);
      }
    }
    final tr = trWords.isEmpty ? _titleCase(base) : trWords.join(' ');
    final la = laWords.isEmpty ? _titleCase(base) : laWords.join(' ');
    return AnatomicalTerm(
      tr: _capitalize(tr),
      la: _capitalize(la),
      en: _titleCase(normalized),
      systemId: systemId,
    );
  }

  static String _guessSystem(String normalized) {
    bool has(List<String> keys) => keys.any(normalized.contains);
    if (has(['artery', 'vein', 'aorta', 'vena', 'heart', 'capillary'])) {
      return SystemIds.cardiovascular;
    }
    if (has(['brain', 'cortex', 'nucleus', 'nerve', 'spinal', 'lobe', 'gyrus',
        'sulcus', 'thalamus', 'cerebell', 'hippocamp'])) {
      return SystemIds.nervous;
    }
    if (has(['lung', 'bronch', 'trachea', 'larynx', 'pleura', 'alveol'])) {
      return SystemIds.respiratory;
    }
    if (has(['liver', 'intestin', 'colon', 'duodenum', 'ileum', 'jejunum',
        'stomach', 'pancreas', 'omentum', 'rectum', 'caecum', 'appendix',
        'gallbladder'])) {
      return SystemIds.digestive;
    }
    if (has(['kidney', 'renal', 'ureter', 'bladder', 'uterus', 'ovary',
        'prostate', 'placenta', 'mammary', 'urethra', 'fallopian'])) {
      return SystemIds.urogenital;
    }
    if (has(['lymph', 'spleen', 'thymus', 'tonsil'])) {
      return SystemIds.lymphatic;
    }
    if (has(['skin', 'adipose', 'dermis', 'epidermis'])) {
      return SystemIds.integumentary;
    }
    if (has(['muscle', 'musculus'])) return SystemIds.muscular;
    return SystemIds.skeletal;
  }

  // ─────────────────────────── SMALL UTILITIES ──────────────────────────────
  static String _titleCase(String value) {
    return value
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static String _capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  static String _lowerFirst(String value) =>
      value.isEmpty ? value : value[0].toLowerCase() + value.substring(1);

  // ──────────────────────── GENERATED MESH CATALOG ─────────────────────────
  /// Turkish + Latin names extracted from every GLB node (see
  /// `tool/generate_anatomy_catalog.mjs`). This is what guarantees that no
  /// pickable structure falls back to a raw English node name.
  static final Map<String, AnatomicalTerm> _generated = {
    for (final entry in generatedAnatomyMeshCatalog.entries)
      entry.key: AnatomicalTerm(
        tr: entry.value[0],
        la: entry.value[1],
        en: _titleCase(entry.key),
        systemId: entry.value.length > 2 ? entry.value[2] : SystemIds.skeletal,
      ),
  };

  /// Number of structures with an explicit Turkish + Latin name.
  static int get catalogSize =>
      {..._catalog.keys, ..._generated.keys}.length;

  /// All 3D mesh structures belonging to [systemId], sorted by Turkish name.
  static List<MapEntry<String, AnatomicalTerm>> structuresForSystem(
    String systemId,
  ) {
    final list = _generated.entries
        .where((e) => e.value.systemId == systemId)
        .toList();
    list.sort((a, b) => a.value.tr.compareTo(b.value.tr));
    return list;
  }

  /// All 2,903 generated Z-Anatomy 3D mesh entries for full-atlas search.
  static List<MapEntry<String, AnatomicalTerm>> allMeshStructures() {
    final list = _generated.entries.toList();
    list.sort((a, b) => a.value.tr.compareTo(b.value.tr));
    return list;
  }

  /// Count of pickable 3D structures inside [systemId].
  static int meshCountForSystem(String systemId) =>
      _generated.values.where((t) => t.systemId == systemId).length;

  // ──────────────────────────── MESH INDEX ──────────────────────────────────
  /// Builds the compact dictionary injected into the WebView so three.js can
  /// report Turkish/Latin names together with the picked mesh name.
  static Map<String, Map<String, String>> meshIndex() {
    return {
      for (final entry in _catalog.entries)
        entry.key: {
          'tr': entry.value.tr,
          'la': entry.value.la,
          'en': _titleCase(entry.key),
          'system': entry.value.systemId,
        },
      for (final entry in _generated.entries)
        entry.key: {
          'tr': entry.value.tr,
          'la': entry.value.la,
          'en': entry.value.en,
          'system': entry.value.systemId,
        },
    };
  }
}
