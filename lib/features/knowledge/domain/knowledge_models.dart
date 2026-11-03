class KnowledgeReview {
  const KnowledgeReview({
    required this.status,
    this.reviewerRole,
    this.reviewerName,
    this.reviewedAt,
    this.notes = '',
  });

  final String status;
  final String? reviewerRole;
  final String? reviewerName;
  final String? reviewedAt;
  final String notes;

  bool get approved => status == 'approved';

  factory KnowledgeReview.fromJson(Map<String, dynamic> json) =>
      KnowledgeReview(
        status: json['status']?.toString() ?? 'needs_review',
        reviewerRole: json['reviewerRole']?.toString(),
        reviewerName: json['reviewerName']?.toString(),
        reviewedAt: json['reviewedAt']?.toString(),
        notes: json['notes']?.toString() ?? '',
      );
}

class KnowledgeCatalog<T> {
  const KnowledgeCatalog({
    required this.catalogId,
    required this.schemaVersion,
    required this.catalogVersion,
    required this.status,
    required this.updatedAt,
    required this.entries,
  });

  final String catalogId;
  final int schemaVersion;
  final String catalogVersion;
  final String status;
  final String updatedAt;
  final List<T> entries;
}

class KnowledgeSource {
  const KnowledgeSource({
    required this.title,
    required this.publisher,
    required this.url,
    required this.claimSupported,
    this.publishedAt,
    this.accessedAt,
  });

  final String title;
  final String publisher;
  final String url;
  final String claimSupported;
  final String? publishedAt;
  final String? accessedAt;

  factory KnowledgeSource.fromJson(Map<String, dynamic> json) =>
      KnowledgeSource(
        title: json['title']?.toString() ?? '',
        publisher: json['publisher']?.toString() ?? '',
        url: json['url']?.toString() ?? '',
        claimSupported: json['claimSupported']?.toString() ?? '',
        publishedAt: json['publishedAt']?.toString(),
        accessedAt: json['accessedAt']?.toString(),
      );
}

class ExerciseKnowledge {
  const ExerciseKnowledge({
    required this.id,
    required this.name,
    required this.movementPattern,
    required this.primaryMuscleGroups,
    required this.equipmentIds,
    required this.difficulty,
    required this.instructions,
    required this.coachingCues,
    required this.commonErrors,
    required this.regressions,
    required this.progressions,
    required this.safetyNotes,
    required this.sources,
    required this.review,
  });

  final String id;
  final String name;
  final String movementPattern;
  final List<String> primaryMuscleGroups;
  final List<String> equipmentIds;
  final String difficulty;
  final List<String> instructions;
  final List<String> coachingCues;
  final List<String> commonErrors;
  final List<String> regressions;
  final List<String> progressions;
  final List<String> safetyNotes;
  final List<KnowledgeSource> sources;
  final KnowledgeReview review;

  factory ExerciseKnowledge.fromJson(Map<String, dynamic> json) =>
      ExerciseKnowledge(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        movementPattern: json['movementPattern']?.toString() ?? '',
        primaryMuscleGroups: _stringList(json['primaryMuscleGroups']),
        equipmentIds: _stringList(json['equipmentIds']),
        difficulty: json['difficulty']?.toString() ?? 'unspecified',
        instructions: _stringList(json['instructions']),
        coachingCues: _stringList(json['coachingCues']),
        commonErrors: _stringList(json['commonErrors']),
        regressions: _stringList(json['regressions']),
        progressions: _stringList(json['progressions']),
        safetyNotes: _stringList(json['safetyNotes']),
        sources: _objectList(json['sources'])
            .map(KnowledgeSource.fromJson)
            .toList(growable: false),
        review: KnowledgeReview.fromJson(_objectMap(json['review'])),
      );
}

class MealIngredient {
  const MealIngredient({
    required this.foodId,
    required this.name,
    required this.amount,
    required this.unit,
  });

  final String foodId;
  final String name;
  final num amount;
  final String unit;

  factory MealIngredient.fromJson(Map<String, dynamic> json) => MealIngredient(
    foodId: json['foodId']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    amount: json['amount'] is num ? json['amount'] as num : 0,
    unit: json['unit']?.toString() ?? 'g',
  );
}

class MealKnowledge {
  const MealKnowledge({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.servings,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    required this.dietaryTags,
    required this.allergenTags,
    required this.nutritionPerServing,
    required this.storageNotes,
    required this.sources,
    required this.review,
  });

  final String id;
  final String name;
  final String cuisine;
  final int servings;
  final int prepMinutes;
  final List<MealIngredient> ingredients;
  final List<String> steps;
  final List<String> dietaryTags;
  final List<String> allergenTags;
  final Map<String, num> nutritionPerServing;
  final String storageNotes;
  final List<KnowledgeSource> sources;
  final KnowledgeReview review;

  factory MealKnowledge.fromJson(Map<String, dynamic> json) => MealKnowledge(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    cuisine: json['cuisine']?.toString() ?? '',
    servings: json['servings'] is num ? (json['servings'] as num).toInt() : 0,
    prepMinutes: json['prepMinutes'] is num
        ? (json['prepMinutes'] as num).toInt()
        : 0,
    ingredients: _objectList(json['ingredients'])
        .map(MealIngredient.fromJson)
        .toList(growable: false),
    steps: _stringList(json['steps']),
    dietaryTags: _stringList(json['dietaryTags']),
    allergenTags: _stringList(json['allergenTags']),
    nutritionPerServing: _numberMap(json['nutritionPerServing']),
    storageNotes: json['storageNotes']?.toString() ?? '',
    sources: _objectList(json['sources'])
        .map(KnowledgeSource.fromJson)
        .toList(growable: false),
    review: KnowledgeReview.fromJson(_objectMap(json['review'])),
  );
}

List<String> _stringList(Object? value) => value is List
    ? value.whereType<String>().toList(growable: false)
    : const [];

List<Map<String, dynamic>> _objectList(Object? value) => value is List
    ? value.whereType<Map>().map(_convertMap).toList(growable: false)
    : const [];

Map<String, dynamic> _objectMap(Object? value) =>
    value is Map ? _convertMap(value) : const {};

Map<String, dynamic> _convertMap(Map value) =>
    value.map<String, dynamic>((key, item) => MapEntry(key.toString(), item));

Map<String, num> _numberMap(Object? value) {
  if (value is! Map) return const {};
  return value.map<String, num>((key, item) {
    if (item is! num) {
      throw FormatException('Nutrition field "$key" must be numeric.');
    }
    return MapEntry(key.toString(), item);
  });
}
