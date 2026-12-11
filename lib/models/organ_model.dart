import 'package:flutter/material.dart';

/// A single anatomical structure (organ, bone, muscle, vessel, nerve...).
///
/// Terminology follows *Terminologia Anatomica* (TA2): every entry carries a
/// Turkish name (`nameTr`) and its Latin counterpart (`nameLatin`).
class OrganModel {
  /// Stable, URL-safe identifier (also used as the favorites key).
  final String id;

  /// Turkish name, e.g. "Uyluk Kemiği".
  final String nameTr;

  /// Latin name, e.g. "Os femoris".
  final String nameLatin;

  /// English name, used by search and as a fallback label.
  final String nameEn;

  /// System this structure belongs to (`AnatomyTerms.systems[x].id`).
  final String systemId;

  /// Turkish name of the owning system, e.g. "İskelet Sistemi".
  final String systemNameTr;

  /// Latin name of the owning system, e.g. "Systema skeletale".
  final String systemNameLatin;

  /// Whole-body or isolated `.glb` used for male anatomy.
  final String glbModelPathMale;

  /// Whole-body or isolated `.glb` used for female anatomy.
  final String glbModelPathFemale;

  /// Mesh/node names inside the GLB that identify this structure. They are
  /// what raycasting reports back from the WebView (e.g. `left femur`).
  final List<String> meshNodeNames;

  /// Detailed anatomical and physiological description (Turkish).
  final String descriptionTr;

  /// Clinical / surgical relevance (Turkish).
  final String clinicalNotesTr;

  /// Camera target (anatomical focus point) in the shared body coordinate
  /// space used by the HRA models: X right, Y up (feet = 0), Z forward.
  final List<double> defaultCameraTarget;

  /// Camera orbit around [defaultCameraTarget] as `[radius, phi, theta]`
  /// (three.js spherical coordinates).
  final List<double> cameraOrbit;

  /// Optional 2D image used as a fallback / thumbnail in cards.
  final String imagePath;

  final List<String> additionalImages;

  final bool isFavorite;

  const OrganModel({
    required this.id,
    required this.nameTr,
    required this.nameLatin,
    this.nameEn = '',
    required this.systemId,
    required this.systemNameTr,
    required this.systemNameLatin,
    this.glbModelPathMale = '',
    this.glbModelPathFemale = '',
    this.meshNodeNames = const [],
    this.descriptionTr = '',
    this.clinicalNotesTr = '',
    this.defaultCameraTarget = const [0.0, 0.45, 0.0],
    this.cameraOrbit = const [1.1, 1.2, 0.6],
    this.imagePath = '',
    this.additionalImages = const [],
    this.isFavorite = false,
  });

  // ── Backwards compatible getters (older screens use these names) ──────────

  String get title => nameTr;
  String get description => descriptionTr;
  String get category => systemNameTr;
  String? get modelPath => glbModelPathMale;
  bool get interactive3D => glbModelPathMale.isNotEmpty;
  String? get interactiveModelPath =>
      glbModelPathMale.isEmpty ? null : glbModelPathMale;

  /// Model path for the requested biological sex.
  String glbPathFor(String gender) {
    if (gender != 'female') return glbModelPathMale;
    return glbModelPathFemale.isNotEmpty
        ? glbModelPathFemale
        : glbModelPathMale;
  }

  /// All GLB files that can contain this structure.
  List<String> get allModelPaths => <String>{
        glbModelPathMale,
        glbModelPathFemale,
      }.where((p) => p.isNotEmpty).toList();

  /// Latin name without parenthetical translations, for compact badges.
  String get shortNameLatin => nameLatin.split('(').first.trim();

  /// Lower-cased haystack used by search screens.
  String get searchableText =>
      '$nameTr $nameLatin $nameEn $systemNameTr $systemNameLatin'
          .toLowerCase();

  factory OrganModel.fromMap(Map<String, dynamic> map, String id) {
    return OrganModel(
      id: id,
      nameTr: map['nameTr'] ?? map['title'] ?? '',
      nameLatin: map['nameLatin'] ?? '',
      nameEn: map['nameEn'] ?? '',
      systemId: map['systemId'] ?? '',
      systemNameTr: map['systemNameTr'] ?? map['category'] ?? '',
      systemNameLatin: map['systemNameLatin'] ?? '',
      glbModelPathMale: map['glbModelPathMale'] ?? map['modelPath'] ?? '',
      glbModelPathFemale: map['glbModelPathFemale'] ?? '',
      meshNodeNames: List<String>.from(map['meshNodeNames'] ?? const []),
      descriptionTr: map['descriptionTr'] ?? map['description'] ?? '',
      clinicalNotesTr: map['clinicalNotesTr'] ?? '',
      defaultCameraTarget: List<double>.from(
        (map['defaultCameraTarget'] ?? const [0.0, 0.45, 0.0])
            .map((e) => (e as num).toDouble()),
      ),
      cameraOrbit: List<double>.from(
        (map['cameraOrbit'] ?? const [1.1, 1.2, 0.6])
            .map((e) => (e as num).toDouble()),
      ),
      imagePath: map['imagePath'] ?? '',
      additionalImages: List<String>.from(map['additionalImages'] ?? const []),
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nameTr': nameTr,
      'nameLatin': nameLatin,
      'nameEn': nameEn,
      'systemId': systemId,
      'systemNameTr': systemNameTr,
      'systemNameLatin': systemNameLatin,
      'glbModelPathMale': glbModelPathMale,
      'glbModelPathFemale': glbModelPathFemale,
      'meshNodeNames': meshNodeNames,
      'descriptionTr': descriptionTr,
      'clinicalNotesTr': clinicalNotesTr,
      'defaultCameraTarget': defaultCameraTarget,
      'cameraOrbit': cameraOrbit,
      'imagePath': imagePath,
      'additionalImages': additionalImages,
      'isFavorite': isFavorite,
    };
  }

  OrganModel copyWith({
    String? id,
    String? nameTr,
    String? nameLatin,
    String? nameEn,
    String? systemId,
    String? systemNameTr,
    String? systemNameLatin,
    String? glbModelPathMale,
    String? glbModelPathFemale,
    List<String>? meshNodeNames,
    String? descriptionTr,
    String? clinicalNotesTr,
    List<double>? defaultCameraTarget,
    List<double>? cameraOrbit,
    String? imagePath,
    List<String>? additionalImages,
    bool? isFavorite,
  }) {
    return OrganModel(
      id: id ?? this.id,
      nameTr: nameTr ?? this.nameTr,
      nameLatin: nameLatin ?? this.nameLatin,
      nameEn: nameEn ?? this.nameEn,
      systemId: systemId ?? this.systemId,
      systemNameTr: systemNameTr ?? this.systemNameTr,
      systemNameLatin: systemNameLatin ?? this.systemNameLatin,
      glbModelPathMale: glbModelPathMale ?? this.glbModelPathMale,
      glbModelPathFemale: glbModelPathFemale ?? this.glbModelPathFemale,
      meshNodeNames: meshNodeNames ?? this.meshNodeNames,
      descriptionTr: descriptionTr ?? this.descriptionTr,
      clinicalNotesTr: clinicalNotesTr ?? this.clinicalNotesTr,
      defaultCameraTarget: defaultCameraTarget ?? this.defaultCameraTarget,
      cameraOrbit: cameraOrbit ?? this.cameraOrbit,
      imagePath: imagePath ?? this.imagePath,
      additionalImages: additionalImages ?? this.additionalImages,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

/// One of the nine anatomical systems shown in the atlas.
class AnatomySystemModel {
  final String id;

  /// Turkish name, e.g. "İskelet Sistemi".
  final String nameTr;

  /// Latin name, e.g. "Systema skeletale".
  final String nameLatin;

  final String nameEn;

  /// Short Turkish explanation of the system's function.
  final String descriptionTr;

  /// Whole-body layer GLB paths (male). Empty when no reference model has
  /// been bundled yet (e.g. the muscular system).
  final List<String> glbModelPathsMale;

  final List<String> glbModelPathsFemale;

  /// Layer colour used by the 3D canvas and the legend.
  final Color accentColor;

  /// Default opacity for this layer (skin starts ghosted / X-Ray).
  final double defaultOpacity;

  /// Optional 2D fallback image (used only if 3D cannot be rendered).
  final String fallbackImagePath;

  /// Whether this system is rendered as a translucent shell.
  final bool xrayByDefault;

  const AnatomySystemModel({
    required this.id,
    required this.nameTr,
    required this.nameLatin,
    required this.nameEn,
    required this.descriptionTr,
    this.glbModelPathsMale = const [],
    this.glbModelPathsFemale = const [],
    this.accentColor = const Color(0xFF5B7CFA),
    this.defaultOpacity = 1.0,
    this.fallbackImagePath = '',
    this.xrayByDefault = false,
  });

  bool get hasModel => glbModelPathsMale.isNotEmpty;

  String get displayName => '$nameTr — $nameLatin';

  List<String> layersFor(String gender) {
    if (gender != 'female') return glbModelPathsMale;
    return glbModelPathsFemale.isNotEmpty
        ? glbModelPathsFemale
        : glbModelPathsMale;
  }

  AnatomySystemModel copyWith({
    String? descriptionTr,
    List<String>? glbModelPathsMale,
    List<String>? glbModelPathsFemale,
    Color? accentColor,
    double? defaultOpacity,
    String? fallbackImagePath,
    bool? xrayByDefault,
  }) {
    return AnatomySystemModel(
      id: id,
      nameTr: nameTr,
      nameLatin: nameLatin,
      nameEn: nameEn,
      descriptionTr: descriptionTr ?? this.descriptionTr,
      glbModelPathsMale: glbModelPathsMale ?? this.glbModelPathsMale,
      glbModelPathsFemale: glbModelPathsFemale ?? this.glbModelPathsFemale,
      accentColor: accentColor ?? this.accentColor,
      defaultOpacity: defaultOpacity ?? this.defaultOpacity,
      fallbackImagePath: fallbackImagePath ?? this.fallbackImagePath,
      xrayByDefault: xrayByDefault ?? this.xrayByDefault,
    );
  }
}
