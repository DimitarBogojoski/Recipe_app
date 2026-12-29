import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

class FavoritesService {
  final _col = FirebaseFirestore.instance.collection('favorites');

  /// ID-ња на сите омилени (за да се обојат срцата).
  Stream<Set<String>> idsStream() =>
      _col.snapshots().map((s) => s.docs.map((d) => d.id).toSet());

  /// Сите омилени јадења.
  Stream<List<Meal>> mealsStream() => _col.snapshots().map(
    (s) => s.docs
        .map(
          (d) => Meal(
            id: d.id,
            name: d.data()['name'] ?? '',
            thumb: d.data()['thumb'] ?? '',
          ),
        )
        .toList(),
  );

  Future<void> toggle(Meal meal, {required bool isFavorite}) {
    final doc = _col.doc(meal.id);
    return isFavorite
        ? doc.delete()
        : doc.set({
            'name': meal.name,
            'thumb': meal.thumb,
            'addedAt': FieldValue.serverTimestamp(),
          });
  }
}
