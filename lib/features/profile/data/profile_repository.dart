import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  ProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();
    return document.data();
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((document) => document.data());
  }

  Future<void> saveBasicProfile({
    required String uid,
    required String name,
    required DateTime dateOfBirth,
    required String gender,
    String? photoUrl,
  }) async {
    final userDocument = _firestore.collection('users').doc(uid);
    final existingDocument = await userDocument.get();

    final profileData = <String, dynamic>{
      'uid': uid,
      'name': name.trim(),
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'gender': gender,
      'onboardingComplete': false,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!existingDocument.exists) {
      profileData['createdAt'] = FieldValue.serverTimestamp();
    }

    if (photoUrl != null && photoUrl.isNotEmpty) {
      profileData['photoUrl'] = photoUrl;
    }

    await userDocument.set(profileData, SetOptions(merge: true));
  }

  Future<void> saveMeasurements({
    required String uid,
    required Map<String, String> measurements,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'measurements': measurements,
      'measurementsUpdatedAt': FieldValue.serverTimestamp(),
      'measurementReminderSnoozedUntil': FieldValue.delete(),
      'onboardingComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> snoozeMeasurementReminder({
    required String uid,
    required DateTime until,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'measurementReminderSnoozedUntil': Timestamp.fromDate(until),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveWorkoutPreferences({
    required String uid,
    required int daysPerWeek,
    required String trainingLocation,
    required List<String> equipment,
    required String goal,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'workoutPreferences': {
        'daysPerWeek': daysPerWeek,
        'trainingLocation': trainingLocation,
        'equipment': equipment,
        'goal': goal,
      },
      'workoutPreferencesComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveWorkoutSetup({
    required String uid,
    required int daysPerWeek,
    required String trainingLocation,
    required List<String> equipmentIds,
  }) async {
    if (daysPerWeek < 1 || daysPerWeek > 7) {
      throw ArgumentError('Training days must be between 1 and 7.');
    }

    if (trainingLocation != 'gym' && trainingLocation != 'home') {
      throw ArgumentError('Training location must be gym or home.');
    }

    final uniqueEquipmentIds = equipmentIds.toSet().toList()..sort();
    if (uniqueEquipmentIds.isEmpty) {
      throw ArgumentError('Select at least one equipment option.');
    }

    await _firestore.collection('users').doc(uid).set({
      'workoutSetup': {
        'schemaVersion': 1,
        'daysPerWeek': daysPerWeek,
        'trainingLocation': trainingLocation,
        'equipmentIds': uniqueEquipmentIds,
        'status': 'saved',
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'workoutSetupDraft': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getWorkoutSetup(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();
    final setup = document.data()?['workoutSetup'];

    if (setup is Map<String, dynamic>) {
      return setup;
    }
    if (setup is Map) {
      return Map<String, dynamic>.from(setup);
    }
    return null;
  }

  Future<void> saveWorkoutSetupDraft({
    required String uid,
    required int daysPerWeek,
    required String? trainingLocation,
    required List<String> equipmentIds,
    required bool isCustomDays,
    required bool showCatalogue,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'workoutSetupDraft': {
        'schemaVersion': 1,
        'daysPerWeek': daysPerWeek.clamp(1, 7),
        'trainingLocation': trainingLocation,
        'equipmentIds': equipmentIds.toSet().toList()..sort(),
        'isCustomDays': isCustomDays,
        'showCatalogue': showCatalogue,
        'status': 'draft',
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getWorkoutSetupDraft(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();
    final draft = document.data()?['workoutSetupDraft'];

    if (draft is Map<String, dynamic>) {
      return draft;
    }
    if (draft is Map) {
      return Map<String, dynamic>.from(draft);
    }
    return null;
  }

  Future<void> saveTrainingExperience({
    required String uid,
    required String experienceLevel,
  }) async {
    const allowedLevels = {'beginner', 'intermediate', 'advanced'};
    if (!allowedLevels.contains(experienceLevel)) {
      throw ArgumentError('Choose a valid training experience level.');
    }

    await _firestore.collection('users').doc(uid).set({
      'trainingProfile': {
        'experienceLevel': experienceLevel,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveTrainingProfile({
    required String uid,
    required String goal,
    required String safetyResponse,
    required List<String> healthFlags,
    required List<String> accessNeeds,
    required bool safetyNoticeAcknowledged,
  }) async {
    const allowedGoals = {
      'build_lean_muscle',
      'gain_muscle_size',
      'body_recomposition',
      'improve_strength',
      'reduce_body_fat',
      'improve_endurance',
      'general_fitness',
    };
    const allowedSafetyResponses = {
      'no_known_limitations',
      'adapt_my_plan',
      'prefer_not_to_say',
    };

    if (!allowedGoals.contains(goal)) {
      throw ArgumentError('Choose a valid training goal.');
    }
    if (!allowedSafetyResponses.contains(safetyResponse)) {
      throw ArgumentError('Choose a safety response to continue.');
    }
    if (!safetyNoticeAcknowledged) {
      throw ArgumentError('Acknowledge the safety note before continuing.');
    }
    if (safetyResponse == 'adapt_my_plan' &&
        healthFlags.isEmpty &&
        accessNeeds.isEmpty) {
      throw ArgumentError('Choose at least one item to adapt for.');
    }

    await _firestore.collection('users').doc(uid).set({
      'trainingProfile': {
        'schemaVersion': 1,
        'goal': goal,
        'safetyResponse': safetyResponse,
        'healthFlags': healthFlags.toSet().toList()..sort(),
        'accessNeeds': accessNeeds.toSet().toList()..sort(),
        'safetyNoticeAcknowledged': safetyNoticeAcknowledged,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'trainingProfileComplete': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getTrainingProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();
    final trainingProfile = document.data()?['trainingProfile'];

    if (trainingProfile is Map<String, dynamic>) {
      return trainingProfile;
    }
    if (trainingProfile is Map) {
      return Map<String, dynamic>.from(trainingProfile);
    }
    return null;
  }
}
