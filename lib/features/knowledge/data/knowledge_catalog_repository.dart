import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/knowledge_models.dart';

class KnowledgeCatalogRepository {
  const KnowledgeCatalogRepository({this._bundle});

  final AssetBundle? _bundle;

  Future<KnowledgeCatalog<ExerciseKnowledge>> loadExerciseCatalog() async {
    final catalog = await _load('assets/data/knowledge/exercises.json');
    return KnowledgeCatalog<ExerciseKnowledge>(
      catalogId: catalog['catalogId']?.toString() ?? '',
      schemaVersion: (catalog['schemaVersion'] as num?)?.toInt() ?? 0,
      catalogVersion: catalog['catalogVersion']?.toString() ?? '',
      status: catalog['status']?.toString() ?? 'draft',
      updatedAt: catalog['updatedAt']?.toString() ?? '',
      entries: _records(
        catalog,
        'exercises',
      ).map(ExerciseKnowledge.fromJson).toList(growable: false),
    );
  }

  Future<KnowledgeCatalog<MealKnowledge>> loadMealCatalog() async {
    final catalog = await _load('assets/data/knowledge/meals.json');
    return KnowledgeCatalog<MealKnowledge>(
      catalogId: catalog['catalogId']?.toString() ?? '',
      schemaVersion: (catalog['schemaVersion'] as num?)?.toInt() ?? 0,
      catalogVersion: catalog['catalogVersion']?.toString() ?? '',
      status: catalog['status']?.toString() ?? 'draft',
      updatedAt: catalog['updatedAt']?.toString() ?? '',
      entries: _records(
        catalog,
        'meals',
      ).map(MealKnowledge.fromJson).toList(growable: false),
    );
  }

  Future<List<ExerciseKnowledge>> loadExercises({
    bool approvedOnly = false,
  }) async {
    final records = (await loadExerciseCatalog()).entries;
    if (!approvedOnly) return records;
    return records.where((entry) => entry.review.approved).toList();
  }

  Future<List<MealKnowledge>> loadMeals({bool approvedOnly = false}) async {
    final records = (await loadMealCatalog()).entries;
    if (!approvedOnly) return records;
    return records.where((entry) => entry.review.approved).toList();
  }

  Future<Map<String, dynamic>> _load(String assetPath) async {
    final content = await (_bundle ?? rootBundle).loadString(assetPath);
    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw FormatException('$assetPath must contain a JSON object.');
    }
    return decoded.map<String, dynamic>(
      (key, value) => MapEntry(key.toString(), value),
    );
  }

  List<Map<String, dynamic>> _records(
    Map<String, dynamic> catalog,
    String key,
  ) {
    final records = catalog[key];
    if (records is! List) {
      throw FormatException('Knowledge catalogue is missing "$key".');
    }
    return records
        .whereType<Map>()
        .map((record) {
          return record.map<String, dynamic>(
            (key, value) => MapEntry(key.toString(), value),
          );
        })
        .toList(growable: false);
  }
}
