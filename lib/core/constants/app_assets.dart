abstract class AppAssets {
  // ── Icons ────────────────────────────────────────────────────────────────
  static const String _iconsPath = 'assets/icons';
  static const String appIcon = '$_iconsPath/app_icon.png';
  static const String navHome = '$_iconsPath/nav_home_icon.svg';
  static const String navCategory = '$_iconsPath/nav_category_icon.svg';
  static const String navFavorite = '$_iconsPath/nav_favorite_icon.svg';
  static const String navProfile = '$_iconsPath/nav_profile_icon.svg';
  static const String search = '$_iconsPath/search_icon.svg';
  static const String favorite = '$_iconsPath/favorite_icon.svg';
  static const String favoriteFilled = '$_iconsPath/favorite_filled_icon.svg';
  static const String theme = '$_iconsPath/theme_icon.svg';
  static const String back = '$_iconsPath/back_icon.svg';
  static const String google = '$_iconsPath/google_icon.svg';
  static const String apple = '$_iconsPath/apple_icon.svg';
  static const String alert = '$_iconsPath/alert_icon.svg';
  static const String delete = '$_iconsPath/delete_icon.svg';
  static const String logout = '$_iconsPath/logout_icon.svg';
  static const String changePassword = '$_iconsPath/change_password_icon.svg';

  // ── Images & SVGs ────────────────────────────────────────────────────────
  static const String _imagesPath = 'assets/images';
  static const String appCover = '$_imagesPath/app_cover.jpg';
  static const String onboarding1 = '$_imagesPath/onboarding_image_01.svg';
  static const String onboarding1Dark =
      '$_imagesPath/onboarding_image_01_dark.svg';
  static const String onboarding2 = '$_imagesPath/onboarding_image_02.svg';
  static const String onboarding2Dark =
      '$_imagesPath/onboarding_image_02_dark.svg';
  static const String onboarding3 = '$_imagesPath/onboarding_image_03.svg';
  static const String onboarding3Dark =
      '$_imagesPath/onboarding_image_03_dark.svg';

  // ── Unified Z-Anatomy 3D System Models (CC BY-SA 4.0 / CC BY-SA 2.1 JP) ──
  // Every file is a self-contained binary glTF 2.0 (.glb) exported in the exact
  // same Y-up metre coordinate frame so all 10 systems overlay seamlessly.
  static const String _systemsPath = 'assets/models/systems';

  static const String skeletalSystem = '$_systemsPath/skeletal.glb';
  static const String jointsSystem = '$_systemsPath/joints.glb';
  static const String muscularSystem = '$_systemsPath/muscular.glb';
  static const String cardiovascularSystem = '$_systemsPath/cardiovascular.glb';
  static const String lymphaticSystem = '$_systemsPath/lymphatic.glb';
  static const String nervousSystem = '$_systemsPath/nervous.glb';
  static const String respiratorySystem = '$_systemsPath/respiratory.glb';
  static const String digestiveSystem = '$_systemsPath/digestive.glb';
  static const String urogenitalSystem = '$_systemsPath/urogenital.glb';
  static const String integumentarySystem = '$_systemsPath/integumentary.glb';

  // Backwards-compatible aliases pointing to the unified system GLBs.
  static const String skeleton = skeletalSystem;
  static const String skeletonMale = skeletalSystem;
  static const String skeletonFemale = skeletalSystem;
  static const String muscularSystemMale = muscularSystem;
  static const String muscularSystemFemale = muscularSystem;
  static const String bloodVasculatureMale = cardiovascularSystem;
  static const String bloodVasculatureFemale = cardiovascularSystem;
  static const String heartMale = cardiovascularSystem;
  static const String heartFemale = cardiovascularSystem;
  static const String brainMale = nervousSystem;
  static const String brainFemale = nervousSystem;
  static const String spinalCordMale = nervousSystem;
  static const String spinalCordFemale = nervousSystem;
  static const String nervousSystemMale = nervousSystem;
  static const String nervousSystemFemale = nervousSystem;
  static const String lungMale = respiratorySystem;
  static const String lungFemale = respiratorySystem;
  static const String tracheaMale = respiratorySystem;
  static const String tracheaFemale = respiratorySystem;
  static const String larynxMale = respiratorySystem;
  static const String larynxFemale = respiratorySystem;
  static const String liverMale = digestiveSystem;
  static const String liverFemale = digestiveSystem;
  static const String stomachMale = digestiveSystem;
  static const String stomachFemale = digestiveSystem;
  static const String pancreasMale = digestiveSystem;
  static const String pancreasFemale = digestiveSystem;
  static const String smallIntestineMale = digestiveSystem;
  static const String smallIntestineFemale = digestiveSystem;
  static const String largeIntestineMale = digestiveSystem;
  static const String largeIntestineFemale = digestiveSystem;
  static const String kidneyLeftMale = urogenitalSystem;
  static const String kidneyRightMale = urogenitalSystem;
  static const String urinaryBladderMale = urogenitalSystem;
  static const String spleenMale = lymphaticSystem;
  static const String spleenFemale = lymphaticSystem;
  static const String lymphNodeMale = lymphaticSystem;
  static const String lymphNodeFemale = lymphaticSystem;
  static const String thymusMale = lymphaticSystem;
  static const String thymusFemale = lymphaticSystem;
  static const String palatineTonsilLeftMale = lymphaticSystem;
  static const String palatineTonsilLeftFemale = lymphaticSystem;
  static const String skinMale = integumentarySystem;
  static const String skinFemale = integumentarySystem;
  static const String adiposeMale = integumentarySystem;
  static const String adiposeFemale = integumentarySystem;
  static const String eyeLeftMale = nervousSystem;
  static const String eyeLeftFemale = nervousSystem;
  static const String eyeRightMale = nervousSystem;
  static const String eyeRightFemale = nervousSystem;
  static const String mainBronchusMale = respiratorySystem;
  static const String mainBronchusFemale = respiratorySystem;
  static const String mouthMale = digestiveSystem;
  static const String mouthFemale = digestiveSystem;
  static const String esophagusMale = digestiveSystem;
  static const String esophagusFemale = digestiveSystem;
  static const String gallbladderMale = digestiveSystem;
  static const String gallbladderFemale = digestiveSystem;
  static const String omentumMale = digestiveSystem;
  static const String omentumFemale = digestiveSystem;
  static const String epiploicAppendageMale = digestiveSystem;
  static const String epiploicAppendageFemale = digestiveSystem;
  static const String kidneyLeftFemale = urogenitalSystem;
  static const String kidneyRightFemale = urogenitalSystem;
  static const String renalPelvisLeftMale = urogenitalSystem;
  static const String renalPelvisLeftFemale = urogenitalSystem;
  static const String renalPelvisRightMale = urogenitalSystem;
  static const String renalPelvisRightFemale = urogenitalSystem;
  static const String ureterLeftMale = urogenitalSystem;
  static const String ureterLeftFemale = urogenitalSystem;
  static const String ureterRightMale = urogenitalSystem;
  static const String ureterRightFemale = urogenitalSystem;
  static const String urinaryBladderFemale = urogenitalSystem;
  static const String prostateMale = urogenitalSystem;
  static const String uterusFemale = urogenitalSystem;
  static const String ovaryLeftFemale = urogenitalSystem;
  static const String ovaryRightFemale = urogenitalSystem;
  static const String fallopianTubeLeftFemale = urogenitalSystem;
  static const String fallopianTubeRightFemale = urogenitalSystem;
  static const String placentaFemale = urogenitalSystem;
  static const String mammaryGlandLeftFemale = integumentarySystem;
  static const String pelvisMale = skeletalSystem;
  static const String pelvisFemale = skeletalSystem;
  static const String sternumFemale = skeletalSystem;
  static const String kneeLeftMale = jointsSystem;
  static const String kneeLeftFemale = jointsSystem;
  static const String intervertebralDiskMale = jointsSystem;
  static const String intervertebralDiskFemale = jointsSystem;

  /// All 10 unified anatomical system GLB files.
  static const List<String> allModels = [
    skeletalSystem,
    jointsSystem,
    muscularSystem,
    cardiovascularSystem,
    lymphaticSystem,
    nervousSystem,
    respiratorySystem,
    digestiveSystem,
    urogenitalSystem,
    integumentarySystem,
  ];

  // ── Viewer runtime ───────────────────────────────────────────────────────
  static const String viewerPath = 'assets/viewer';
  static const String threeJs = '$viewerPath/three.min.js';
  static const String orbitControls = '$viewerPath/OrbitControls.js';
  static const String gltfLoader = '$viewerPath/GLTFLoader.js';
  static const String dracoDecoder = '$viewerPath/draco_decoder.js';
  static const String meshoptDecoder = '$viewerPath/meshopt_decoder.js';
  static const String viewerApp = '$viewerPath/viewer_app.js';
}
