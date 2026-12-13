<p align="center">
  <img src="docs/app_cover.jpg" alt="Human Almanac 3D Cover" width="100%" style="border-radius:16px;" />
</p>

<p align="center">
  <img src="docs/app_icon.png" alt="Human Almanac 3D Icon" width="84" />
</p>

# Human Almanac 3D — Etkileşimli 3D İnsan Anatomisi Atlası

[![Live 3D Web Atlas](https://img.shields.io/badge/Canl%C4%B1%203D%20Atlas-GitHub%20Pages-2bf5a5?style=for-the-badge&logo=three.js&logoColor=0e1219)](https://ahmetreis4666.github.io/human-almanac-3d/)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Three.js](https://img.shields.io/badge/Three.js-WebGL%20PBR-000000?style=for-the-badge&logo=three.js&logoColor=white)](https://threejs.org)
[![Code License: MIT](https://img.shields.io/badge/Kod%20Lisans%C4%B1-MIT-blue?style=for-the-badge)](LICENSE)
[![Models License: CC BY-SA 4.0](https://img.shields.io/badge/3D%20Modeller-CC%20BY--SA%204.0-orange?style=for-the-badge)](LICENSE-MODELS.md)

**Human Almanac 3D**, tıp ve sağlık bilimleri öğrencileri ile anatomi meraklıları için geliştirilmiş; **tek koordinat sisteminde %100 hizalı 10 insan anatomisi sistemini**, **2.903 tek tek tıklanabilir 3D yapıyı**, **673 tam vücut damarı için %100 Terminologia Anatomica (TA2) Latince + Türkçe sözlüğü** ve **gerçek zamanlı 3D diseksiyon araçlarını** bir araya getiren çapraz platform (Windows, Android, iOS & Web) anatomi atlasıdır.

> **[Canlı 3D Web Atlasını Tarayıcıda Aç (GitHub Pages) →](https://ahmetreis4666.github.io/human-almanac-3d/)**

---

## Öne Çıkan Özellikler

- **Tek Koordinatlı 10 Uyumlu 3D Sistem (~42 MB, 60 FPS):** Tüm sistemler tek bir Z-Anatomy (Y-up, metre) uzayından dışa aktarılmıştır; iskelet, eklemler, kaslar, damarlar, sinirler, lenfatik sistem ve iç organlar sıfır kaymayla üst üste oturur.
- **673 Tam Vücut Damarında %100 TA2 Latince + Türkçe Adlandırma:** Aorttan serebral dallara, koroner arterlerden ayak parmaklarına kadar her atardamar (*Arteria*) ve toplardamar (*Vena*) kürasyonlu Türkçe + Latince karşılığıyla tıklandığında anında tanınır.
- **3D Diseksiyon ve Ders Araçları:**
  - **Gizle / Geri Al / Tümünü Göster:** Katman katman canlı diseksiyon.
  - **İzole Et & Komşuluğu Gör (X-Ray Soluklaştırma):** Seçili yapıyı öne çıkarıp çevre dokuları %10 opaklığa indirerek damar-sinir-organ komşuluğunu inceleme.
  - **3D Pin / Etiketler:** Seçilen yapıların dünya koordinatına kilitlenen yüzer Türkçe + Latince pinler.
  - **Anatomik Düzlemler ve Gerçek Zamanlı Kesit:** Sagittal (*Planum sagittale*), Koronal (*Planum coronale*) ve Transvers (*Planum transversum*) düzlemleri + canlı 3D kesit (clipping plane) kaydırıcısı.
  - **Akıllı Raycasting Kamera Odaklama:** Arkada konumlanan yapılarda (örn. *Atlas (C1)*, *Axis*, *Skapula*, *Sakrum*) kamera otomatik olarak engelleri algılar ve küresel yörüngede arka açıya dönerek yapıyı engelsiz yakınlaştırır.
  - **Arter / Ven / Kalp Hızlı Filtresi:** Dolaşım sisteminde yalnızca atardamarları, toplardamarları veya kalbi filtreleme.
- **Yapılandırılmış Türkçe Anatomi Ders Kartları:** Her yapı için topografi, fizyolojik görev, köken/origo, dallar/insersiyo, kanlanma/innervasyon ve klinik korelasyon/sınav ipuçları.
- **Tam Atlas Arama:** 2.903 yapının tamamında Türkçe, Latince ve damar/sistem türüne göre anlık arama.

---

## Dahil Edilen 10 Anatomik Sistem

| # | Sistem (Türkçe) | Terminologia Anatomica (Latince) | GLB Dosyası | 3D Yapı | Boyut |
|:-:|:---|:---|:---|---:|---:|
| 1 | **İskelet Sistemi** | *Systema skeletale* | `skeletal.glb` | 277 | 5.04 MB |
| 2 | **Eklemler ve Bağlar** | *Systema articulare* | `joints.glb` | 413 | 3.49 MB |
| 3 | **Kas Sistemi** | *Systema musculare* | `muscular.glb` | 683 | 7.73 MB |
| 4 | **Kardiyovasküler (Damar) Sistemi** | *Systema cardiovasculare* | `cardiovascular.glb` | **673** | 7.47 MB |
| 5 | **Lenfatik ve İmmün Sistem** | *Systema lymphoideum* | `lymphatic.glb` | 163 | 1.45 MB |
| 6 | **Sinir Sistemi ve Duyu Organları** | *Systema nervosum* | `nervous.glb` | 576 | 7.62 MB |
| 7 | **Solunum Sistemi** | *Systema respiratorium* | `respiratory.glb` | 40 | 1.72 MB |
| 8 | **Sindirim Sistemi** | *Systema digestorium* | `digestive.glb` | 46 | 2.51 MB |
| 9 | **Üriner ve Üreme Sistemi** | *Systema urogenitale* | `urogenital.glb` | 31 | 0.43 MB |
| 10 | **Örtü (Deri) Sistemi (X-Ray)** | *Integumentum commune* | `integumentary.glb` | 1 | 4.67 MB |
| | **Toplam** | | **10 self-contained GLB** | **2.903** | **42.13 MB** |

---

## Teknik Mimari

```text
human_almanac_3d/
├── assets/
│   ├── models/systems/         # 10 tek koordinatlı CC BY-SA 4.0 Z-Anatomy GLB
│   └── viewer/                 # Three.js r147 PBR motoru, diseksiyon, düzlem/kesit & pinler
├── docs/                       # GitHub Pages canlı 3D web atlası ve tanıtım sitesi
├── lib/
│   ├── core/data/              # TA2 sözlük (2.903 yapı), 673 damar verisi, Türkçe ders notları
│   ├── core/widgets/           # Loopback HTTP AssetServer + çapraz platform 3D WebView köprüsü
│   ├── models/                 # OrganModel & AnatomySystemModel
│   └── screens/                # Ana Atlas HUD, Sistemler, Arama, Ders Kartı, Profil & Lisanslar
├── tool/
│   ├── sync_z_anatomy.mjs      # Z-Anatomy indirme, CC BY-NC ayıklama, iç organ ayrıştırma & doğrulama
│   ├── vascular_ta2_dictionary.mjs # 673 damar için kürasyonlu TA2 Latince + Türkçe sözlük
│   └── generate_anatomy_catalog.mjs # GLB düğümlerinden Dart kataloğu üretici ve denetleyici
└── .github/workflows/pages.yml # Otomatik GitHub Pages dağıtım hattı
```

---

## Kurulum ve Çalıştırma

### Gereksinimler
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.2.0`)
- Windows masaüstü derlemesi için Visual Studio C++ Build Tools (Edge WebView2)
- (Opsiyonel) Model/sözlük araçları için Node.js (`>= 20`)

### Çalıştırma
```bash
git clone https://github.com/Ahmetreis4666/human-almanac-3d.git
cd human-almanac-3d
flutter pub get

# Windows Masaüstü
flutter run -d windows

# Android / iOS
flutter run
```

### Doğrulama ve Testler
```bash
# 3D model hizalama ve CC BY-NC lisans denetimi
node tool/sync_z_anatomy.mjs --verify

# 673 damar TA2 Türkçe + Latince denetimi
node tool/generate_anatomy_catalog.mjs --check

# Flutter statik analiz ve birim testleri
flutter analyze
flutter test
```

---

## Lisans ve Atıflar (Çift Lisans)

| Bileşen | Lisans | Kaynak / Atıf |
|---|---|---|
| Uygulama Kaynak Kodu (`lib/`, `docs/`, `tool/`) | **MIT** | [LICENSE](LICENSE) |
| 3D Anatomik Sistem Modelleri (`assets/models/systems/*.glb`) | **CC BY-SA 4.0** / **CC BY-SA 2.1 JP** | **Z-Anatomy** (CC BY-SA 4.0), **BodyParts3D / DBCLS** (CC BY-SA 2.1 JP), `DrMuratAltun/anatomi-simulatoru` WebGL dışa aktarımları. Tüm CC BY-NC öğeleri çıkarılmıştır. Bkz. [LICENSE-MODELS.md](LICENSE-MODELS.md) ve [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). |
| Three.js, Meshopt, Draco | **MIT / Apache-2.0** | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) |

> **Tıbbi Uyarı:** Bu yazılım eğitim ve öğrenim amaçlıdır; klinik tanı, tedavi veya cerrahi planlama amacıyla kullanılamaz.
