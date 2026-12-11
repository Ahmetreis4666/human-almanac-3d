import 'package:flutter/material.dart';
import '../models/organ_model.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<OrganModel> _favorites = [];

  List<OrganModel> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(OrganModel organ) {
    return _favorites.any((item) => item.id == organ.id);
  }

  void toggleFavorite(OrganModel organ) {
    final index = _favorites.indexWhere((item) => item.id == organ.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(organ.copyWith(isFavorite: true));
    }
    notifyListeners();
  }
}