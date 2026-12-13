import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/data/anatomy_terms.dart';

/// Yerel olarak kaydedilen tekil 3D anatomik yapı (favori veya son incelenen).
class SavedStructure {
  final String meshKey;
  final String nameTr;
  final String nameLatin;
  final String systemId;
  final int timestampMs;

  const SavedStructure({
    required this.meshKey,
    required this.nameTr,
    required this.nameLatin,
    required this.systemId,
    required this.timestampMs,
  });

  Map<String, dynamic> toJson() => {
        'meshKey': meshKey,
        'nameTr': nameTr,
        'nameLatin': nameLatin,
        'systemId': systemId,
        'timestampMs': timestampMs,
      };

  factory SavedStructure.fromJson(Map<String, dynamic> map) => SavedStructure(
        meshKey: (map['meshKey'] ?? '').toString(),
        nameTr: (map['nameTr'] ?? '').toString(),
        nameLatin: (map['nameLatin'] ?? '').toString(),
        systemId: (map['systemId'] ?? SystemIds.skeletal).toString(),
        timestampMs: (map['timestampMs'] is int)
            ? map['timestampMs'] as int
            : int.tryParse('${map['timestampMs']}') ?? 0,
      );
}

/// Kişisel ders notları, alt yapı yer imleri, son incelenen yapılar,
/// 3D Quiz & Flashcard istatistiklerini yerel JSON dosyasında saklayan provider.
class StudyProgressProvider extends ChangeNotifier {
  final Map<String, String> _notes = {};
  final List<SavedStructure> _bookmarkedStructures = [];
  final List<SavedStructure> _recentlyViewed = [];
  final Set<String> _studiedKeys = {};
  final Set<String> _masteredFlashcards = {};

  int _totalQuizQuestions = 0;
  int _correctQuizAnswers = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;

  bool _loaded = false;
  final bool _enableDiskPersistence;

  StudyProgressProvider({bool enableDiskPersistence = true})
      : _enableDiskPersistence = enableDiskPersistence {
    if (_enableDiskPersistence) {
      _loadFromDisk();
    }
  }

  Map<String, String> get notes => Map.unmodifiable(_notes);
  List<SavedStructure> get bookmarkedStructures =>
      List.unmodifiable(_bookmarkedStructures);
  List<SavedStructure> get recentlyViewed => List.unmodifiable(_recentlyViewed);
  Set<String> get studiedKeys => Set.unmodifiable(_studiedKeys);
  Set<String> get masteredFlashcards => Set.unmodifiable(_masteredFlashcards);

  int get totalQuizQuestions => _totalQuizQuestions;
  int get correctQuizAnswers => _correctQuizAnswers;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  double get quizAccuracy =>
      _totalQuizQuestions == 0 ? 0.0 : _correctQuizAnswers / _totalQuizQuestions;

  String noteFor(String meshKey) =>
      _notes[AnatomyTerms.normalize(meshKey)] ?? '';

  bool hasNote(String meshKey) => noteFor(meshKey).trim().isNotEmpty;

  bool isStructureBookmarked(String meshKey) {
    final norm = AnatomyTerms.normalize(meshKey);
    return _bookmarkedStructures.any((e) => e.meshKey == norm);
  }

  bool isFlashcardMastered(String meshKey) =>
      _masteredFlashcards.contains(AnatomyTerms.normalize(meshKey));

  void setNote(String meshKey, String text) {
    final norm = AnatomyTerms.normalize(meshKey);
    if (norm.isEmpty) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _notes.remove(norm);
    } else {
      _notes[norm] = trimmed;
      _studiedKeys.add(norm);
    }
    notifyListeners();
    _saveToDisk();
  }

  void toggleStructureBookmark({
    required String meshKey,
    required String nameTr,
    required String nameLatin,
    required String systemId,
  }) {
    final norm = AnatomyTerms.normalize(meshKey);
    if (norm.isEmpty) return;
    final idx = _bookmarkedStructures.indexWhere((e) => e.meshKey == norm);
    if (idx >= 0) {
      _bookmarkedStructures.removeAt(idx);
    } else {
      _bookmarkedStructures.insert(
        0,
        SavedStructure(
          meshKey: norm,
          nameTr: nameTr,
          nameLatin: nameLatin,
          systemId: systemId,
          timestampMs: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      _studiedKeys.add(norm);
    }
    notifyListeners();
    _saveToDisk();
  }

  void recordStructureViewed({
    required String meshKey,
    required String nameTr,
    required String nameLatin,
    required String systemId,
  }) {
    final norm = AnatomyTerms.normalize(meshKey);
    if (norm.isEmpty) return;
    _studiedKeys.add(norm);
    _recentlyViewed.removeWhere((e) => e.meshKey == norm);
    _recentlyViewed.insert(
      0,
      SavedStructure(
        meshKey: norm,
        nameTr: nameTr,
        nameLatin: nameLatin,
        systemId: systemId,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (_recentlyViewed.length > 30) {
      _recentlyViewed.removeRange(30, _recentlyViewed.length);
    }
    notifyListeners();
    _saveToDisk();
  }

  void recordQuizAnswer({required bool isCorrect, String? meshKey}) {
    _totalQuizQuestions += 1;
    if (isCorrect) {
      _correctQuizAnswers += 1;
      _currentStreak += 1;
      if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
      if (meshKey != null && meshKey.isNotEmpty) {
        _studiedKeys.add(AnatomyTerms.normalize(meshKey));
      }
    } else {
      _currentStreak = 0;
    }
    notifyListeners();
    _saveToDisk();
  }

  void markFlashcardMastered(String meshKey, bool mastered) {
    final norm = AnatomyTerms.normalize(meshKey);
    if (norm.isEmpty) return;
    if (mastered) {
      _masteredFlashcards.add(norm);
      _studiedKeys.add(norm);
    } else {
      _masteredFlashcards.remove(norm);
    }
    notifyListeners();
    _saveToDisk();
  }

  void resetStats() {
    _totalQuizQuestions = 0;
    _correctQuizAnswers = 0;
    _currentStreak = 0;
    _bestStreak = 0;
    _masteredFlashcards.clear();
    notifyListeners();
    _saveToDisk();
  }

  File? _resolveStorageFile() {
    if (kIsWeb) return null;
    try {
      final base = Platform.environment['APPDATA'] ??
          Platform.environment['XDG_CONFIG_HOME'] ??
          Platform.environment['HOME'] ??
          Directory.systemTemp.path;
      final dir = Directory('$base${Platform.pathSeparator}human_almanac_3d');
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      return File('${dir.path}${Platform.pathSeparator}study_progress.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadFromDisk() async {
    if (_loaded) return;
    _loaded = true;
    final file = _resolveStorageFile();
    if (file == null || !file.existsSync()) return;
    try {
      final raw = await file.readAsString();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final n = data['notes'];
      if (n is Map) {
        n.forEach((k, v) {
          if (k is String && v is String && v.trim().isNotEmpty) {
            _notes[k] = v;
          }
        });
      }
      final b = data['bookmarks'];
      if (b is List) {
        for (final item in b) {
          if (item is Map<String, dynamic>) {
            _bookmarkedStructures.add(SavedStructure.fromJson(item));
          }
        }
      }
      final r = data['recent'];
      if (r is List) {
        for (final item in r) {
          if (item is Map<String, dynamic>) {
            _recentlyViewed.add(SavedStructure.fromJson(item));
          }
        }
      }
      final s = data['studied'];
      if (s is List) {
        _studiedKeys.addAll(s.map((e) => e.toString()));
      }
      final m = data['mastered'];
      if (m is List) {
        _masteredFlashcards.addAll(m.map((e) => e.toString()));
      }
      _totalQuizQuestions = (data['totalQuiz'] as num?)?.toInt() ?? 0;
      _correctQuizAnswers = (data['correctQuiz'] as num?)?.toInt() ?? 0;
      _currentStreak = (data['currentStreak'] as num?)?.toInt() ?? 0;
      _bestStreak = (data['bestStreak'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } catch (_) {
      // Ignore corrupt local file gracefully.
    }
  }

  Future<void> _saveToDisk() async {
    if (!_enableDiskPersistence) return;
    final file = _resolveStorageFile();
    if (file == null) return;
    try {
      final payload = jsonEncode({
        'notes': _notes,
        'bookmarks': _bookmarkedStructures.map((e) => e.toJson()).toList(),
        'recent': _recentlyViewed.map((e) => e.toJson()).toList(),
        'studied': _studiedKeys.toList(),
        'mastered': _masteredFlashcards.toList(),
        'totalQuiz': _totalQuizQuestions,
        'correctQuiz': _correctQuizAnswers,
        'currentStreak': _currentStreak,
        'bestStreak': _bestStreak,
      });
      await file.writeAsString(payload);
    } catch (_) {
      // Ignore write failures in sandboxed/read-only environments.
    }
  }
}
