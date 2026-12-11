import 'anatomy_terms.dart';

/// Structured Turkish anatomy lesson & clinical notes for any 3D structure.
class AnatomyStudyNote {
  final String summaryTr;
  final String functionTr;
  final String originLabel;
  final String originValueTr;
  final String insertionLabel;
  final String insertionValueTr;
  final String vascularAndNerveTr;
  final String clinicalNotesTr;

  /// `'artery' | 'vein' | 'heart' | 'none'`
  final String vesselKind;

  const AnatomyStudyNote({
    required this.summaryTr,
    required this.functionTr,
    required this.originLabel,
    required this.originValueTr,
    required this.insertionLabel,
    required this.insertionValueTr,
    required this.vascularAndNerveTr,
    required this.clinicalNotesTr,
    this.vesselKind = 'none',
  });
}

/// Curated Turkish medical-school study notes for major vessels, organs, bones,
/// muscles, joints and nerves, plus intelligent regional fallback for all
/// ~2,900 pickable Z-Anatomy structures.
class AnatomyStudyNotes {
  AnatomyStudyNotes._();

  static String detectVesselKind(String normalizedMeshName, String systemId) {
    final n = normalizedMeshName.toLowerCase();
    if (systemId != SystemIds.cardiovascular) return 'none';
    if (RegExp(r'\b(vein|vena|venae|venous|sinus|plexus|v\. )\b').hasMatch(n) ||
        n.contains('vena cava') ||
        n.contains('azygos') ||
        n.contains('saphenous') ||
        n.contains('jugular') ||
        n.contains('cephalic') ||
        n.contains('basilic') ||
        n.contains('portal')) {
      if (!n.contains('artery') && !n.contains('arteria') && !n.contains('aorta')) {
        return 'vein';
      }
    }
    if (RegExp(r'\b(artery|arteria|arteries|aorta|aortic|trunk|truncus|branch|ramus|arch|arcus)\b')
        .hasMatch(n)) {
      if (n.contains('vein') || n.contains('vena')) return 'vein';
      return 'artery';
    }
    if (RegExp(r'\b(heart|atrium|ventricle|valve|valva|septum|myocard|pericard|auricle|chordae|papillary|trabecul|cusp|cor)\b')
        .hasMatch(n)) {
      return 'heart';
    }
    return 'artery';
  }

  static final Map<String, AnatomyStudyNote> _curated = {
    // ────────────────────────── ARTERLER (ARTERIAE) ─────────────────────────
    'aorta': const AnatomyStudyNote(
      summaryTr:
          'Vücudun en büyük atardamarıdır. Sol karıncıktan (Ventriculus sinister) çıkar; çıkan aort, aort yayı, torasik ve abdominal aort bölümlerinden oluşur.',
      functionTr:
          'Oksijenden zengin kanı kalpten sistemik dolaşıma yüksek basınçla iletir; elastik duvarı sayesinde Windkessel etkisiyle diyastolde de kan akımını sürdürür.',
      originLabel: 'Köken (Çıkış)',
      originValueTr: 'Sol karıncık (Ventriculus sinister — Ostium aortae)',
      insertionLabel: 'Bitiş / Ana Dallar',
      insertionValueTr:
          'L4 düzeyinde sağ ve sol A. iliaca communis’e ayrılır. Koroner, brakiyosefalik, karotis, subklavyen, çölyak, mezenterik ve renal dalları verir.',
      vascularAndNerveTr: 'Vasa vasorum ile beslenir; sempatik pleksus (Plexus aorticus) ile innerve olur.',
      clinicalNotesTr:
          'Aort diseksiyonu, abdominal aort anevrizması (AAA) ve aort koarktasyonu en kritik klinik tablolardır. Aort kapağı sağ 2. interkostal aralıkta dinlenir.',
      vesselKind: 'artery',
    ),
    'ascending aorta': const AnatomyStudyNote(
      summaryTr:
          'Aortun perikard boşluğu içinde yukarı-sağa doğru uzanan ilk ~5 cm’lik bölümüdür.',
      functionTr:
          'Sol ventrikülden pompalanan kanı aort yayına ve kalp kasını besleyen koroner arterlere iletir.',
      originLabel: 'Köken',
      originValueTr: 'Sol ventrikül aort kapağı düzeyi (Sinus aortae — Valsalva sinüsleri)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr: 'A. coronaria dextra ve A. coronaria sinistra (yalnızca 2 ana dal).',
      vascularAndNerveTr: 'Perikard içinde bulunur; kalp tabanına komşudur.',
      clinicalNotesTr:
          'Tip A aort diseksiyonu çıkan aortu tutar ve acil cerrahi gerektirir. Aort kökündeki sinüsler koroner kanlanmanın diyastolde dolmasını sağlar.',
      vesselKind: 'artery',
    ),
    'aortic arch': const AnatomyStudyNote(
      summaryTr:
          'Manubrium sterni arkasında T4 (angulus sterni) düzeyinde başlayıp arkaya-sola kıvrılan aort bölümüdür.',
      functionTr:
          'Baş, boyun ve üst ekstremitelere oksijenli kan taşıyan üç ana büyük damarı verir.',
      originLabel: 'Köken',
      originValueTr: 'Aorta ascendens devamı (2. sağ sternokostal eklem düzeyi)',
      insertionLabel: '3 Ana Dalı (Sağdan Sola)',
      insertionValueTr:
          '1) Truncus brachiocephalicus, 2) A. carotis communis sinistra, 3) A. subclavia sinistra.',
      vascularAndNerveTr:
          'Sol N. laryngeus recurrens aort yayının altından (Ligamentum arteriosum arkasından) dolanır.',
      clinicalNotesTr:
          'Aort yayı anevrizması sol N. laryngeus recurrens’e bası yaparak ses kısıklığına (Ortner sendromu) neden olabilir. Aort koarktasyonu sıklıkla istmus bölgesinde görülür.',
      vesselKind: 'artery',
    ),
    'thoracic aorta': const AnatomyStudyNote(
      summaryTr:
          'Arka mediastinumda T4’ten T12’deki hiatus aorticus’a kadar omurganın sol ön yüzü boyunca inen aort bölümüdür.',
      functionTr: 'Göğüs duvarını, bronşları, yemek borusunu ve perikardı besler.',
      originLabel: 'Köken',
      originValueTr: 'Arcus aortae devamı (T4 alt kenarı)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr:
          'Aa. intercostales posteriores (3-11), A. subcostalis, Rr. bronchiales, Rr. oesophagei, Aa. phrenicae superiores.',
      vascularAndNerveTr: 'Önünde özofagus, sağında ductus thoracicus ve V. azygos komşudur.',
      clinicalNotesTr:
          'Adamkiewicz arteri (A. radicularis magna) sıklıkla T9-T12 sol arka interkostal arterden çıkar; torasik aort cerrahisinde korunmazsa parapleji gelişebilir.',
      vesselKind: 'artery',
    ),
    'abdominal aorta': const AnatomyStudyNote(
      summaryTr:
          'Diyaframdaki hiatus aorticus’tan (T12) L4 omur gövdesine kadar retroperitoneal uzanan ana karın atardamarıdır.',
      functionTr: 'Tüm karın içi organlara, böbreklere, karın duvarına ve alt ekstremitelere kan taşır.',
      originLabel: 'Köken',
      originValueTr: 'Aorta thoracica devamı (T12, hiatus aorticus)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr:
          'Tek visseral: Truncus coeliacus (T12), A. mesenterica superior (L1), A. mesenterica inferior (L3). Çift: A. renalis (L1-L2), A. gonadalis. Terminal: Aa. iliacae communes (L4).',
      vascularAndNerveTr: 'Sağında V. cava inferior, önünde pankreas ve sol renal ven yer alır.',
      clinicalNotesTr:
          'Abdominal aort anevrizmaları (AAA) en sık renal arterlerin altında (infrarenal) gelişir; 5,5 cm üzerinde rüptür riski yüksektir.',
      vesselKind: 'artery',
    ),
    'brachiocephalic trunk': const AnatomyStudyNote(
      summaryTr:
          'Aort yayının ilk ve en kalın dalıdır; sağ sternoklaviküler eklem arkasında ikiye ayrılır.',
      functionTr: 'Sağ baş-boyun yarısı ve sağ üst ekstremiteye oksijenli kan taşır.',
      originLabel: 'Köken',
      originValueTr: 'Arcus aortae (ilk dal)',
      insertionLabel: 'Terminal Dalları',
      insertionValueTr: 'A. carotis communis dextra ve A. subclavia dextra.',
      vascularAndNerveTr: 'Önünden sol V. brachiocephalica çaprazlar; arkasında trakea bulunur.',
      clinicalNotesTr:
          'Trakeostomi sırasında yüksek seyirli brakiyosefalik gövde yaralanma riski taşır.',
      vesselKind: 'artery',
    ),
    'common carotid artery': const AnatomyStudyNote(
      summaryTr:
          'Boynun her iki yanında vagina carotica içinde V. jugularis interna ve N. vagus ile birlikte yükselen ana baş-boyun atardamarıdır.',
      functionTr: 'Beyin, yüz, boyun ve kafatası dokularının temel arteriyel kanlanmasını sağlar.',
      originLabel: 'Köken',
      originValueTr: 'Sağda Truncus brachiocephalicus; solda doğrudan Arcus aortae.',
      insertionLabel: 'Bifürkasyon (C4 / Tiroid kıkırdak üst kenarı)',
      insertionValueTr: 'A. carotis interna (beyin/göz) ve A. carotis externa (yüz/boyun).',
      vascularAndNerveTr:
          'Bifürkasyonda baroreseptör (Sinus caroticus — IX) ve kemoreseptör (Glomus caroticum) bulunur.',
      clinicalNotesTr:
          'Karotis nabzı M. sternocleidomastoideus ön kenarından palpe edilir. Aterosklerotik plaklar en sık karotis bifürkasyonunda gelişip inme (SVO) nedeni olur.',
      vesselKind: 'artery',
    ),
    'internal carotid artery': const AnatomyStudyNote(
      summaryTr:
          'Boyunda dal vermeden canalis caroticus yoluyla kafatasına giren ve beynin ön 2/3’ünü besleyen ana arterdir.',
      functionTr: 'Serebral hemisferlerin büyük bölümünü ve gözü (A. ophthalmica) besler.',
      originLabel: 'Köken',
      originValueTr: 'A. carotis communis bifürkasyonu (C4 düzeyi)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr:
          'A. ophthalmica, A. communicans posterior, A. choroidea anterior, A. cerebri anterior ve A. cerebri media.',
      vascularAndNerveTr: 'Sinus cavernosus içinden N. abducens (VI) ile birlikte geçer.',
      clinicalNotesTr:
          'Karotis stenozu geçici iskemik atak (GİA) ve amorozis fugaks (geçici tek taraflı görme kaybı) yapabilir. Willis poligonunun ön dolaşımını oluşturur.',
      vesselKind: 'artery',
    ),
    'external carotid artery': const AnatomyStudyNote(
      summaryTr:
          'Boyundan başlayıp parotis bezi içinde iki terminal dala ayrılan, yüz ve saçlı deriyi besleyen ana arterdir.',
      functionTr: 'Boyun organları, dil, yüz kasları, çene, kulak ve kafa derisinin kanlanmasını sağlar.',
      originLabel: 'Köken',
      originValueTr: 'A. carotis communis (C4 düzeyi)',
      insertionLabel: '8 Dalı',
      insertionValueTr:
          'A. thyroidea sup., A. pharyngea ascendens, A. lingualis, A. facialis, A. occipitalis, A. auricularis post., A. maxillaris, A. temporalis superficialis.',
      vascularAndNerveTr: 'N. hypoglossus (XII) tarafından çaprazlanır.',
      clinicalNotesTr:
          'A. maxillaris’in dalı olan A. meningea media, pterion kırıklarında yırtılarak epidural hematom oluşturur.',
      vesselKind: 'artery',
    ),
    'subclavian artery': const AnatomyStudyNote(
      summaryTr:
          'Birinci kaburga üzerinden ve M. scalenus anterior arkasından geçerek üst ekstremiteye uzanan ana arterdir.',
      functionTr: 'Üst ekstremite, arka beyin dolaşımı (A. vertebralis) ve göğüs ön duvarını besler.',
      originLabel: 'Köken',
      originValueTr: 'Sağda Truncus brachiocephalicus; solda Arcus aortae.',
      insertionLabel: 'Başlıca Dalları & Devamı',
      insertionValueTr:
          'A. vertebralis, A. thoracica interna, Truncus thyrocervicalis, Truncus costocervicalis. 1. kaburga dış kenarında A. axillaris adını alır.',
      vascularAndNerveTr: 'Plexus brachialis gövdeleriyle yakın komşudur.',
      clinicalNotesTr:
          'Subklavyen çalma sendromunda proksimal darlık nedeniyle A. vertebralis’ten ters akım gelişir. A. thoracica interna (LIMA) koroner bypass greftinde altın standarttır.',
      vesselKind: 'artery',
    ),
    'brachial artery': const AnatomyStudyNote(
      summaryTr:
          'M. teres major alt kenarından fossa cubiti’ye kadar kolun iç-ön yüzünde ilerleyen ana kol atardamarıdır.',
      functionTr: 'Kol kasları, humerus ve dirsek eklemini besler; ön kol arterlerine ayrılır.',
      originLabel: 'Köken',
      originValueTr: 'A. axillaris devamı (M. teres major alt kenarı)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr: 'A. profunda brachii; dirsekte A. radialis ve A. ulnaris’e ayrılır.',
      vascularAndNerveTr: 'N. medianus ile yakından seyreder; aponeurosis bicipitalis altında korunur.',
      clinicalNotesTr:
          'Kan basıncı (tansiyon) ölçümünde stetoskop fossa cubiti’de A. brachialis üzerine konur. Suprakondiler humerus kırıklarında yaralanma riski yüksektir.',
      vesselKind: 'artery',
    ),
    'radial artery': const AnatomyStudyNote(
      summaryTr:
          'Ön kolun dış (lateral) yanında M. brachioradialis altında el bileğine uzanan arterdir.',
      functionTr: 'Ön kol dış kaslarını ve derin palmar arkusu besler.',
      originLabel: 'Köken',
      originValueTr: 'A. brachialis (fossa cubiti)',
      insertionLabel: 'Bitiş / Dalları',
      insertionValueTr: 'Anatomik enfiye çukurundan geçip Arcus palmaris profundus’u oluşturur.',
      vascularAndNerveTr: 'N. radialis’in yüzeysel dalı ile komşudur.',
      clinicalNotesTr:
          'Klinikte nabız palpe etmek ve arteriyel kan gazı (AKG) almak için en sık kullanılan damardır. Öncesinde Allen testi ile ulnar kollateral dolaşım kontrol edilir.',
      vesselKind: 'artery',
    ),
    'ulnar artery': const AnatomyStudyNote(
      summaryTr:
          'Ön kolun iç (medial) yanında ilerleyip Guyon kanalından ele giren arterdir.',
      functionTr: 'Ön kol fleksör kaslarını ve elin yüzeysel palmar arkusunu besler.',
      originLabel: 'Köken',
      originValueTr: 'A. brachialis (fossa cubiti)',
      insertionLabel: 'Bitiş / Dalları',
      insertionValueTr: 'A. interossea communis ve Arcus palmaris superficialis.',
      vascularAndNerveTr: 'Ön kolun distal 2/3’ünde N. ulnaris’in hemen dış tarafında seyreder.',
      clinicalNotesTr:
          'El bileği kesilerinde N. ulnaris ile birlikte yaralanabilir.',
      vesselKind: 'artery',
    ),
    'celiac trunk': const AnatomyStudyNote(
      summaryTr:
          'Abdominal aortun T12 düzeyinde ön yüzünden çıkan kısa (~1,5 cm) ilk büyük tek visseral dalıdır.',
      functionTr: 'Ön bağırsak (foregut) türevlerinin tamamını (mide, karaciğer, safra, dalak, proksimal duodenum, pankreas başı) besler.',
      originLabel: 'Köken',
      originValueTr: 'Aorta abdominalis (T12 düzeyi)',
      insertionLabel: '3 Ana Dalı (Tripus Halleri)',
      insertionValueTr: 'A. gastrica sinistra, A. splenica (lienalis) ve A. hepatica communis.',
      vascularAndNerveTr: 'Plexus coeliacus (güneş sinir ağı) tarafından sarılır.',
      clinicalNotesTr:
          'Median arkuat ligaman sendromunda diyafram krusu çölyak gövdeye bası yaparak yemek sonrası karın ağrısına yol açabilir.',
      vesselKind: 'artery',
    ),
    'superior mesenteric artery': const AnatomyStudyNote(
      summaryTr:
          'Abdominal aorttan L1 düzeyinde çıkan ve orta bağırsak (midgut) organlarını besleyen büyük arterdir.',
      functionTr: 'Duodenumun alt yarısı, jejunum, ileum, çekum, apandis, çıkan kolon ve transvers kolonun 2/3 proksimalini besler.',
      originLabel: 'Köken',
      originValueTr: 'Aorta abdominalis (L1 düzeyi, pankreas boynu arkası)',
      insertionLabel: 'Başlıca Dalları',
      insertionValueTr:
          'A. pancreaticoduodenalis inf., Aa. jejunales/ileales, A. ileocolica, A. colica dextra, A. colica media.',
      vascularAndNerveTr: 'Sol renal veni ve duodenumun 3. parçasını önden çaprazlar.',
      clinicalNotesTr:
          'Aort ile SMA arasındaki açının daralması sol renal veni sıkıştırabilir (Fındıkkıran / Nutcracker sendromu) veya duodenumu sıkıştırabilir (SMA sendromu). Akut mezenter iskemisinin en sık yeridir.',
      vesselKind: 'artery',
    ),
    'renal artery': const AnatomyStudyNote(
      summaryTr:
          'Abdominal aorttan L1-L2 düzeyinde iki yana ayrılarak böbrek hilusuna giren yüksek akımlı arterlerdir.',
      functionTr: 'Kalp debisinin yaklaşık %20-25’ini böbreklere filtrasyon ve oksijenlenme için taşır.',
      originLabel: 'Köken',
      originValueTr: 'Aorta abdominalis (L1-L2 arası)',
      insertionLabel: 'Dalları',
      insertionValueTr: 'A. suprarenalis inferior ve 5 segmental böbrek arteri (end-arter!).',
      vascularAndNerveTr: 'Sağ renal arter daha uzundur ve V. cava inferior arkasından geçer.',
      clinicalNotesTr:
          'Segmental renal arterler uç arterdir (anastomoz yapmaz); tıkanmaları kama şeklinde böbrek enfarktına yol açar. Renal arter stenozu sekonder hipertansiyon nedenidir.',
      vesselKind: 'artery',
    ),
    'femoral artery': const AnatomyStudyNote(
      summaryTr:
          'Ligamentum inguinale arkasında A. iliaca externa’nın devamı olarak uyluk ön yüzünde uzanan ana bacak atardamarıdır.',
      functionTr: 'Uyluk kaslarını ve devamıyla (A. poplitea) tüm alt ekstremiteyi besler.',
      originLabel: 'Köken',
      originValueTr: 'A. iliaca externa (Lig. inguinale orta noktası)',
      insertionLabel: 'Başlıca Dalları & Devamı',
      insertionValueTr: 'A. profunda femoris; Hiatus adductorius’tan geçerek A. poplitea adını alır.',
      vascularAndNerveTr:
          'Trigonum femorale içinde dıştan içe NAVEL düzeni: N. femoralis, A. femoralis, V. femoralis.',
      clinicalNotesTr:
          'Koroner anjiyografi ve kateterizasyonda en yaygın giriş yoludur. Kasık nabzı spina iliaca anterior superior ile symphysis pubis orta noktasında alınır.',
      vesselKind: 'artery',
    ),
    'popliteal artery': const AnatomyStudyNote(
      summaryTr:
          'Fossa poplitea’nın en derininde eklem kapsülüne bitişik seyreden femoral arter devamıdır.',
      functionTr: 'Diz eklemi çevresindeki kollateral ağı ve bacağın tüm arterlerini besler.',
      originLabel: 'Köken',
      originValueTr: 'A. femoralis (Hiatus adductorius)',
      insertionLabel: 'Terminal Dalları',
      insertionValueTr: 'A. tibialis anterior ve A. tibialis posterior (M. popliteus alt kenarı).',
      vascularAndNerveTr: 'Dıştan içe / yüzeyselden derine: N. tibialis, V. poplitea, A. poplitea.',
      clinicalNotesTr:
          'Arka diz çıkıklarında ve distal femur kırıklarında yaralanma riski en yüksek damardır; popliteal anevrizma en sık periferik arter anevrizmasıdır.',
      vesselKind: 'artery',
    ),
    'pulmonary trunk': const AnatomyStudyNote(
      summaryTr:
          'Sağ karıncıktan çıkıp aort yayı altında sağ ve sol pulmoner arterlere ayrılan ana damardır.',
      functionTr: 'Oksijenden fakir (venöz) kanı gaz değişimi için akciğerlere taşır.',
      originLabel: 'Köken',
      originValueTr: 'Sağ karıncık (Ventriculus dexter — Valva trunci pulmonalis)',
      insertionLabel: 'Terminal Dalları',
      insertionValueTr: 'A. pulmonalis dextra ve A. pulmonalis sinistra.',
      vascularAndNerveTr: 'Ligamentum arteriosum ile arcus aortae’ye bağlıdır.',
      clinicalNotesTr:
          'Pulmoner emboli (özellikle eyer tipi emboli) pulmoner gövde bifürkasyonunu tıkayarak ani sağ kalp yetmezliğine yol açabilir.',
      vesselKind: 'artery',
    ),

    // ────────────────────────── VENLER (VENAE) ──────────────────────────────
    'superior vena cava': const AnatomyStudyNote(
      summaryTr:
          'Sağ ve sol brakiyosefalik venlerin birleşmesiyle oluşan, üst vücut yarısının venöz kanını sağ kulakçığa getiren ana toplardamardır.',
      functionTr: 'Baş, boyun, üst ekstremiteler ve göğüs duvarının venöz drenajını kalbe iletir.',
      originLabel: 'Oluşum (Birleşme)',
      originValueTr: 'V. brachiocephalica dextra + V. brachiocephalica sinistra (1. sağ kıkırdak kaburga arkası)',
      insertionLabel: 'Döküldüğü Yer & Ana Dalı',
      insertionValueTr: 'Sağ kulakçık (Atrium dextrum). Arkadan V. azygos’u alır.',
      vascularAndNerveTr: 'Sağ N. phrenicus hemen dış yüzünden geçer; kapakçık içermez.',
      clinicalNotesTr:
          'Akciğer apeks tümörleri veya lenfoma basısı Vena Cava Superior (VCS) sendromuna (yüz-boyun ödemi, venöz dolgunluk) neden olur.',
      vesselKind: 'vein',
    ),
    'inferior vena cava': const AnatomyStudyNote(
      summaryTr:
          'L5 düzeyinde iki ortak iliyak venin birleşmesiyle oluşan vücudun en geniş toplardamarıdır.',
      functionTr: 'Alt ekstremiteler, pelvis ve karın organlarının venöz kanını sağ kulakçığa taşır.',
      originLabel: 'Oluşum',
      originValueTr: 'V. iliaca communis dextra + sinistra (L5 düzeyi)',
      insertionLabel: 'Döküldüğü Yer & Başlıca Dalları',
      insertionValueTr:
          'T8 düzeyinde diyaframdan geçip Atrium dextrum’a dökülür. Vv. renales, Vv. hepaticae, Vv. lumbales’i alır.',
      vascularAndNerveTr: 'Abdominal aortun sağında, karaciğerin arka oluğunda seyreder.',
      clinicalNotesTr:
          'Derin ven trombozunda (DVT) pulmoner emboliyi önlemek için infrarenal IVC filtresi yerleştirilebilir. Gebelikte sırtüstü yatışta uterus IVC’ye bası yapabilir.',
      vesselKind: 'vein',
    ),
    'internal jugular vein': const AnatomyStudyNote(
      summaryTr:
          'Foramen jugulare’de sinus sigmoideus’un devamı olarak başlayıp vagina carotica içinde inen ana boyun toplardamarıdır.',
      functionTr: 'Beyin, kafa içi sinüsler, yüz ve boyun dokularının venöz kanını drene eder.',
      originLabel: 'Başlangıç',
      originValueTr: 'Foramen jugulare (Sinus sigmoideus devamı)',
      insertionLabel: 'Bitiş',
      insertionValueTr: 'V. subclavia ile birleşerek V. brachiocephalica’yı oluşturur (Angulus venosus).',
      vascularAndNerveTr: 'Sol angulus venosus’a ductus thoracicus dökülür.',
      clinicalNotesTr:
          'Santral venöz kateterizasyon (SVK) için en sık tercih edilen damardır; sağ V. jugularis interna kalbe düz rota izlediği için önceliklidir. Juguler venöz basınç (JVP) sağ kalp dolumunu gösterir.',
      vesselKind: 'vein',
    ),
    'hepatic portal vein': const AnatomyStudyNote(
      summaryTr:
          'V. mesenterica superior ve V. splenica’nın pankreas boynu arkasında birleşmesiyle oluşan fonksiyonel karaciğer damarıdır.',
      functionTr: 'Sindirim kanalından emilen besinlerden zengin kanı işlenmek üzere karaciğer sinüzoidlerine taşır (karaciğer kanının ~%75’i).',
      originLabel: 'Oluşum',
      originValueTr: 'V. mesenterica superior + V. splenica (L1-L2 düzeyi)',
      insertionLabel: 'Bitiş',
      insertionValueTr: 'Porta hepatis’te sağ ve sol dallara ayrılıp karaciğere girer.',
      vascularAndNerveTr: 'Lig. hepatoduodenale içinde A. hepatica propria ve ductus choledochus’un arkasındadır (portal triad).',
      clinicalNotesTr:
          'Karaciğer sirozunda portal hipertansiyon gelişir; özofagus varisleri, caput medusae ve hemoroidler (portokaval anastomozlar) ortaya çıkar.',
      vesselKind: 'vein',
    ),
    'great saphenous vein': const AnatomyStudyNote(
      summaryTr:
          'Ayak sırtının iç kenarından başlayıp bacak ve uyluk iç yüzünde yükselen vücudun en uzun yüzeysel toplardamarıdır.',
      functionTr: 'Alt ekstremitenin medial yüzeysel venöz drenajını sağlar.',
      originLabel: 'Başlangıç',
      originValueTr: 'Arcus venosus dorsalis pedis (Malleolus medialis önü)',
      insertionLabel: 'Döküldüğü Yer',
      insertionValueTr: 'Hiatus saphenus’tan geçerek V. femoralis’e dökülür.',
      vascularAndNerveTr: 'Bacakta N. saphenus ile yakından komşudur.',
      clinicalNotesTr:
          'Koroner arter bypass cerrahisinde (CABG) en sık kullanılan ven greftidir. Kapakçık yetmezliğinde alt ekstremite varisleri gelişir.',
      vesselKind: 'vein',
    ),

    // ────────────────────────── KALP & ANA ORGANLAR ─────────────────────────
    'heart': const AnatomyStudyNote(
      summaryTr:
          'Orta mediastinumda perikard kesesi içinde yer alan, dört odacıklı (2 atrium, 2 ventrikül) kassel pompa organıdır.',
      functionTr: 'Pulmoner ve sistemik dolaşıma sürekli kan pompalayarak dokuların oksijenlenmesini sağlar.',
      originLabel: 'Anatomik Konum',
      originValueTr: 'Mediastinum medium; apeksi sol 5. interkostal aralık, midklaviküler hat.',
      insertionLabel: 'Kapaklar & Odacıklar',
      insertionValueTr: 'Triküspit, Pulmoner, Mitral (biküspit) ve Aort kapakları.',
      vascularAndNerveTr: 'Aa. coronariae (dextra/sinistra); iletim sistemi (SA, AV, His, Purkinje); otonom pleksus.',
      clinicalNotesTr:
          'Koroner arter tıkanıklığı miyokard enfarktüsüne yol açar. Dinleme odakları: Aort (sağ 2. İKA), Pulmoner (sol 2. İKA), Triküspit (sol 4-5. İKA), Mitral (sol 5. İKA).',
      vesselKind: 'heart',
    ),
    'femur': const AnatomyStudyNote(
      summaryTr: 'İnsan vücudunun en uzun, en kalın ve en güçlü uzun kemiğidir.',
      functionTr: 'Gövde ağırlığını pelvisten alt ekstremiteye aktarır; yürüme ve koşmada kaldıraç görevi görür.',
      originLabel: 'Proksimal Eklem',
      originValueTr: 'Articulatio coxae (Caput femoris — Acetabulum)',
      insertionLabel: 'Distal Eklem',
      insertionValueTr: 'Articulatio genus (Tibia ve Patella ile)',
      vascularAndNerveTr: 'A. circumflexa femoris medialis (femur başının ana besleyicisi).',
      clinicalNotesTr:
          'Femur boyun kırıklarında A. circumflexa femoris medialis zedelenirse femur başında avasküler nekroz (AVN) gelişebilir.',
    ),
    'humerus': const AnatomyStudyNote(
      summaryTr: 'Üst ekstremitenin en büyük kemiği olup omuz ile dirsek eklemlerini birleştirir.',
      functionTr: 'Kol ve ön kol kasları için tutunma alanı sağlar ve geniş omuz hareketlerine imkân tanır.',
      originLabel: 'Proksimal Eklem',
      originValueTr: 'Articulatio humeri (Scapula — Cavitas glenoidalis)',
      insertionLabel: 'Distal Eklem',
      insertionValueTr: 'Articulatio cubiti (Radius ve Ulna ile)',
      vascularAndNerveTr: 'A. profunda brachii; üç kritik sinir komşuluğu: Collum chirurgicum (N. axillaris), Sulcus nervi radialis (N. radialis), Epicondylus medialis (N. ulnaris).',
      clinicalNotesTr:
          'Humerus kırıklarında etkilenen seviyeye göre sinir yaralanması (örn. orta şaft kırığında N. radialis hasarı -> düşük el) sınavların klasik sorusudur.',
    ),
    'pectoralis major': const AnatomyStudyNote(
      summaryTr: 'Göğüs ön duvarının en geniş yüzeysel yelpaze biçimli kasıdır.',
      functionTr: 'Kola güçlü adduksiyon, iç rotasyon ve fleksiyon (klaviküler parça) yaptırır.',
      originLabel: 'Origo (Başlangıç)',
      originValueTr: 'Klavikula iç yarısı, sternum ön yüzü, 1-6. kıkırdak kaburgalar ve rektus kılıfı.',
      insertionLabel: 'İnsersiyo (Tutunma)',
      insertionValueTr: 'Humerus — Crista tuberculi majoris.',
      vascularAndNerveTr: 'N. pectoralis medialis ve lateralis; A. thoracoacromialis.',
      clinicalNotesTr:
          'Poland sendromunda doğuştan tek taraflı yokluğu görülebilir. Sulcus deltopectoralis’te V. cephalica seyreder.',
    ),
    'biceps brachii': const AnatomyStudyNote(
      summaryTr: 'Kolun ön kompartmanında iki başlı (caput longum ve caput breve) yüzeysel kastır.',
      functionTr: 'Ön kolun en güçlü supinatörüdür; ayrıca dirseğe ve omuza fleksiyon yaptırır.',
      originLabel: 'Origo (Başlangıç)',
      originValueTr: 'Caput longum: Tuberculum supraglenoidale; Caput breve: Processus coracoideus.',
      insertionLabel: 'İnsersiyo (Tutunma)',
      insertionValueTr: 'Tuberositas radii ve Aponeurosis bicipitalis (lacertus fibrosus).',
      vascularAndNerveTr: 'N. musculocutaneus (C5-C6); A. brachialis dalları.',
      clinicalNotesTr:
          'Biseps tendonu refleksi C5-C6 spinal segmentlerini test eder. Uzun baş tendonu sulcus intertubercularis’te kopabilir ("Popeye deformitesi").',
    ),
    'liver': const AnatomyStudyNote(
      summaryTr: 'Sağ üst kadranda diyafram altında yer alan vücudun en büyük iç organı ve bezidir (~1,5 kg).',
      functionTr: 'Safra üretimi, besin metabolizması, detoksifikasyon, plazma proteini ve pıhtılaşma faktörü sentezi yapar.',
      originLabel: 'Anatomik Konum',
      originValueTr: 'Regio hypochondriaca dextra & epigastrium (8 fonksiyonel Couinaud segmenti).',
      insertionLabel: 'Ana Bağlar & Yapılar',
      insertionValueTr: 'Lig. falciforme, Lig. teres hepatis, Lig. coronarium, Porta hepatis.',
      vascularAndNerveTr: 'Çift kanlanma: V. portae hepatis (%75) + A. hepatica propria (%25); Vv. hepaticae -> IVC.',
      clinicalNotesTr:
          'Pringle manevrasında Lig. hepatoduodenale sıkıştırılarak karaciğer kanaması kontrol edilir. Couinaud segmentasyonu cerrahi rezeksiyonda temeldir.',
    ),
    'stomach': const AnatomyStudyNote(
      summaryTr: 'Yemek borusu ile duodenum arasında yer alan J biçimli sindirim kanalı genişlemesidir.',
      functionTr: 'Mekanik çalkalama, HCl ve pepsinojen salgısıyla kimyasal sindirim ve intrinsik faktör (B12 emilimi) üretimi.',
      originLabel: 'Bölümleri',
      originValueTr: 'Cardia, Fundus gastricus, Corpus gastricum, Pars pylorica (antrum + kanalis).',
      insertionLabel: 'Kurvatürler & Omentum',
      insertionValueTr: 'Curvatura minor (Omentum minus), Curvatura major (Omentum majus).',
      vascularAndNerveTr: 'Truncus coeliacus dalları (Aa. gastricae, Aa. gastroomentales); N. vagus (parasempatik).',
      clinicalNotesTr:
          'Arka duvar ülserleri A. splenica’ya veya pankreasa, küçük kurvatür ülserleri A. gastrica sinistra’ya penetre olup şiddetli kanamaya yol açabilir.',
    ),
  };

  /// Returns a curated or intelligently synthesized Turkish study note for any
  /// picked 3D mesh or organ.
  static AnatomyStudyNote forStructure({
    required String meshName,
    required String nameTr,
    required String nameLatin,
    required String systemId,
    String? customDescriptionTr,
    String? customClinicalTr,
  }) {
    final norm = AnatomyTerms.normalize(meshName);
    final sideStripped = norm
        .replaceFirst(RegExp(r'^(left|right)\s+'), '')
        .replaceAll(RegExp(r'\s+(left|right)$'), '')
        .trim();

    final direct = _curated[norm] ?? _curated[sideStripped];
    if (direct != null) return direct;

    // Try partial root match on curated keys (e.g. "anterior branch of renal artery" -> "renal artery")
    for (final entry in _curated.entries) {
      if (entry.key.length >= 6 && sideStripped.contains(entry.key)) {
        final base = entry.value;
        return AnatomyStudyNote(
          summaryTr:
              '$nameTr ($nameLatin), ${base.originValueTr} hattı ile ilişkili özelleşmiş bir alt yapı/daldır. ${base.summaryTr}',
          functionTr: base.functionTr,
          originLabel: base.originLabel,
          originValueTr: base.originValueTr,
          insertionLabel: base.insertionLabel,
          insertionValueTr: base.insertionValueTr,
          vascularAndNerveTr: base.vascularAndNerveTr,
          clinicalNotesTr: base.clinicalNotesTr,
          vesselKind: detectVesselKind(norm, systemId),
        );
      }
    }

    final vesselKind = detectVesselKind(norm, systemId);
    final region = _detectRegion(norm);
    final sideText = norm.startsWith('left ')
        ? 'Sol tarafta (sinister) konumlanır.'
        : norm.startsWith('right ')
            ? 'Sağ tarafta (dexter) konumlanır.'
            : 'Orta hat veya bilateral yerleşimlidir.';

    if (systemId == SystemIds.cardiovascular) {
      if (vesselKind == 'vein') {
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), $region bölgesindeki dokulardan oksijenden fakir venöz kanı toplayarak merkezi toplardamarlara (V. cava superior/inferior) ileten damardır. $sideText',
          functionTr:
              'Metabolik atıkları ve CO₂’den zengin venöz kanı kalbin sağ kulakçığına doğru geri taşır.',
          originLabel: 'Damar Tipi & Bölge',
          originValueTr: 'Toplardamar (Vena) — $region bölgesi',
          insertionLabel: 'Venöz Akış Yönü',
          insertionValueTr:
              'Periferik kapiller ağdan merkezi venlere ve sağ atriyuma (Atrium dextrum) doğru drenaj.',
          vascularAndNerveTr:
              'Venöz duvar daha ince tunica media içerir; ekstremite venlerinde geri akımı önleyen kapakçıklar bulunur.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Venöz tıkanıklıklar (tromboz) veya kapakçık yetmezliği bölgesel ödem ve venöz staza neden olabilir. Diseksiyon araçlarından "Diğerlerini Soluklaştır" ile bu damarın drenaj rotasını takip edebilirsiniz.',
          vesselKind: 'vein',
        );
      }
      if (vesselKind == 'heart') {
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), kalbin ($sideText) yapısal ve fonksiyonel bütünlüğüne katılan kardiyak bileşendir.',
          functionTr: 'Kalbin sistolik pompa ve diyastolik dolum döngüsünün düzenli çalışmasını destekler.',
          originLabel: 'Anatomik Konum',
          originValueTr: 'Mediastinum medium — Perikard kesesi içi (Cor)',
          insertionLabel: 'Fizyolojik İlişki',
          insertionValueTr: 'Pulmoner ve sistemik dolaşım arasındaki tek yönlü akışı düzenler.',
          vascularAndNerveTr: 'Aa. coronariae (sağ ve sol koroner arterler) ve Sinus coronarius.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Ekokardiyografi ve kalp oskültasyonunda değerlendirilen önemli anatomik referans yapıdır.',
          vesselKind: 'heart',
        );
      }
      return AnatomyStudyNote(
        summaryTr:
            customDescriptionTr?.isNotEmpty == true
                ? customDescriptionTr!
                : '$nameTr ($nameLatin), $region bölgesine oksijenden zengin arteriyel kan taşıyan damardır. $sideText',
        functionTr: 'İlgili organ, kas ve kemik dokularının oksijen ve besin ihtiyacını yüksek basınçla karşılar.',
        originLabel: 'Damar Tipi & Bölge',
        originValueTr: 'Atardamar (Arteria) — $region bölgesi',
        insertionLabel: 'Arteriyel Akış Yönü',
        insertionValueTr: 'Aort ağacından ayrılıp $region bölgesi dokularına ve kollateral ağlara dağılır.',
        vascularAndNerveTr:
            'Kalın düz kaslı tunica media tabakası ve otonom vazomotor innervasyon sayesinde kan akımını düzenler.',
        clinicalNotesTr:
            customClinicalTr?.isNotEmpty == true
                ? customClinicalTr!
                : 'Arteriyel darlık veya yaralanmalar hedef dokuda iskemiye yol açar. Cerrahi ve girişimsel radyolojide komşu sinir/ven ilişkisiyle birlikte öğrenilmelidir.',
        vesselKind: 'artery',
      );
    }

    switch (systemId) {
      case SystemIds.skeletal:
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), $region iskeletinin yapısal desteğini oluşturan kemik dokusudur. $sideText',
          functionTr: 'Mekanik destek, iç organların korunması, kaslara tutunma yüzeyi ve mineral (Ca²⁺/PO₄³⁻) deposu.',
          originLabel: 'Sistem & Bölge',
          originValueTr: 'İskelet Sistemi (Systema skeletale) — $region',
          insertionLabel: 'Etkileşim',
          insertionValueTr: 'Komşu kemiklerle eklem (Articulatio) yapar; bağ ve kas tendonlarına tutunma noktası verir.',
          vascularAndNerveTr: 'Periostal ve nutrisyen arterler (A. nutricia); periost ağrıya duyarlı sinir lifleri içerir.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Radyolojik görüntüleme ve ortopedik travma değerlendirmelerinde temel kemik landmarkıdır.',
        );
      case SystemIds.joints:
        return AnatomyStudyNote(
          summaryTr:
              '$nameTr ($nameLatin), $region bölgesinde kemikler arasındaki eklem stabilitesini ve hareket açıklığını düzenleyen bağ/eklem yapısıdır. $sideText',
          functionTr: 'Eklem yüzeylerini bir arada tutar, aşırı hareketleri sınırlar ve yük dağılımını dengeler.',
          originLabel: 'Sistem & Bölge',
          originValueTr: 'Eklemler ve Bağlar (Systema articulare) — $region',
          insertionLabel: 'Biyomekanik Rol',
          insertionValueTr: 'Fibröz bağ dokusu ve kıkırdak yapısıyla fizyolojik eklem eksenini korur.',
          vascularAndNerveTr: 'Periartiküler arteriyel ağ; Hilton yasası gereği eklemi hareket ettiren kasların sinirleriyle innerve olur.',
          clinicalNotesTr:
              'Burkulma, bağ yırtığı ve osteoartrit gibi kas-iskelet patolojilerinde fizik muayene ve MRG ile değerlendirilir.',
        );
      case SystemIds.muscular:
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), $region bölgesinin hareket ve postür kontrolüne katılan çizgili iskelet kasıdır. $sideText',
          functionTr: 'Aktif kasılma ile komşu eklemlerde hareket oluşturur ve eklem stabilizasyonu sağlar.',
          originLabel: 'Sistem & Bölge',
          originValueTr: 'Kas Sistemi (Systema musculare) — $region',
          insertionLabel: 'Çalışma Prensibi',
          insertionValueTr: 'Tendonları aracılığıyla origo (sabit uç) ile insersiyo (hareketli uç) arasında kuvvet aktarır.',
          vascularAndNerveTr: 'Bölgesel musküler arter dalları ve motor/propriyoseptif somatik sinirler.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Kas-sinir muayenesinde motor güç kaybı, ilgili periferik sinir veya spinal kök lezyonunu lokalize etmeye yardımcı olur.',
        );
      case SystemIds.nervous:
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), $region bölgesinde motor, duyusal veya otonom uyarıları ileten sinir sistemi yapısıdır. $sideText',
          functionTr: 'Merkezi sinir sistemi ile hedef organ/kas/deri arasında elektriksel sinyal iletimi sağlar.',
          originLabel: 'Sistem & Bölge',
          originValueTr: 'Sinir Sistemi (Systema nervosum) — $region',
          insertionLabel: 'İletim Rolü',
          insertionValueTr: 'Afferent (duyu) ve/veya efferent (motor/otonom) lifler taşır.',
          vascularAndNerveTr: 'Vasa nervorum / serebral arterler ile beslenir.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Nörolojik muayenede dermatom, miyotom ve refleks arkı değerlendirmelerinde kritik öneme sahiptir.',
        );
      case SystemIds.lymphatic:
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), $region bölgesinin lenfatik drenaj ve bağışıklık savunmasında rol oynayan lenfoid yapıdır. $sideText',
          functionTr: 'Doku sıvısını süzer, patojenlere karşı immün yanıt başlatır ve lenfi venöz dolaşıma geri kazandırır.',
          originLabel: 'Sistem & Bölge',
          originValueTr: 'Lenfatik ve İmmün Sistem (Systema lymphoideum) — $region',
          insertionLabel: 'Drenaj Yolu',
          insertionValueTr: 'Ductus thoracicus veya Ductus lymphaticus dexter aracılığıyla venöz açıya (Angulus venosus) dökülür.',
          vascularAndNerveTr: 'Bölgesel arteriyel beslenme ve otonom innervasyon.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Enfeksiyonlarda reaktif lenfadenopati, malignitelerde ise tümör metastaz yolaklarının (evreleme) takibinde temel öneme sahiptir.',
        );
      default:
        return AnatomyStudyNote(
          summaryTr:
              customDescriptionTr?.isNotEmpty == true
                  ? customDescriptionTr!
                  : '$nameTr ($nameLatin), ${AnatomyTerms.systemNameTr(systemId)} (${AnatomyTerms.systemNameLatin(systemId)}) içinde $region yerleşimli önemli bir anatomik yapıdır. $sideText',
          functionTr: 'Bağlı olduğu organ sisteminin fizyolojik homeostazına doğrudan katkı sağlar.',
          originLabel: 'Sistem & Bölge',
          originValueTr: '${AnatomyTerms.systemNameTr(systemId)} — $region',
          insertionLabel: 'Anatomik İlişki',
          insertionValueTr: 'Komşu damar, sinir ve organlarla fasyal/seröz zarlar aracılığıyla topografik ilişki içindedir.',
          vascularAndNerveTr: 'Bölgesel visseral arter/ven ağı ve otonom sinir pleksusları.',
          clinicalNotesTr:
              customClinicalTr?.isNotEmpty == true
                  ? customClinicalTr!
                  : 'Anatomi pratiklerinde çevre komşulukları ve damar-sinir paketiyle birlikte incelenmesi önerilir.',
        );
    }
  }

  static String _detectRegion(String norm) {
    if (RegExp(r'(cerebr|carotid|jugular|facial|temporal|occipital|maxill|mandib|lingual|ophthalm|orbital|meninge|nasal|cranial|skull|frontal|parietal|ethmoid|sphenoid|thyroid|cervical|pharyn|laryn|tonsil|parotid|ear|eye|optic)').hasMatch(norm)) {
      return 'Baş ve Boyun';
    }
    if (RegExp(r'(brachial|axillar|subclavi|radial|ulnar|palmar|carpal|metacarp|humer|scapul|clavic|deltoid|pectoral|biceps brachii|triceps|forearm|hand|thumb|finger|cephalic|basilic|cubit)').hasMatch(norm)) {
      return 'Üst Ekstremite';
    }
    if (RegExp(r'(femor|poplite|tibial|fibular|peroneal|saphen|plantar|dorsalis pedis|tarsal|metatars|patell|glute|sartorius|gastrocnem|soleus|foot|toe|knee|ankle|halluc)').hasMatch(norm)) {
      return 'Alt Ekstremite';
    }
    if (RegExp(r'(thorac|intercostal|pulmon|bronch|trache|coronar|cardiac|aortic arch|azygos|stern|rib|costa|mediastin|pericard|thymus|lung|heart|diaphragm|esophag|oesophag)').hasMatch(norm)) {
      return 'Toraks (Göğüs)';
    }
    if (RegExp(r'(pelvi|iliac|pudendal|uter|ovar|prostat|vesic|bladder|rectal|rectum|sacr|coccy|ischia|pubic|obturator|gluteal|testic|penis|scrot|deferens|seminal)').hasMatch(norm)) {
      return 'Pelvis ve Perine';
    }
    if (RegExp(r'(abdom|celiac|coeliac|mesenter|hepat|gastric|splen|renal|kidney|pancrea|duoden|jejun|ileum|colon|colic|caecum|cecum|appendi|gallbladder|cystic|portal|lumbar|psoas|omentum|suprarenal|ureter)').hasMatch(norm)) {
      return 'Abdomen (Karın)';
    }
    return 'Gövde';
  }
}
