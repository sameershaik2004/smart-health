import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'local_workout_plan_builder.dart';

class WorkoutPlanRepository {
  WorkoutPlanRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final LocalWorkoutPlanBuilder _builder = const LocalWorkoutPlanBuilder();

  // The default path is fully local and makes no AI request.
  static const _useLocalPlan = bool.fromEnvironment(
    'USE_LOCAL_WORKOUT_PREVIEW',
    defaultValue: true,
  );
  static const _groqWorkerUrl = String.fromEnvironment('GROQ_WORKER_URL');

  bool get isLocalMode => _useLocalPlan || _groqWorkerUrl.isEmpty;

  Future<Map<String, dynamic>> generatePlan({
    required bool shareProfileWithGroq,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const WorkoutPlanException(
        'Please sign in again to create your plan.',
      );
    }

    if (isLocalMode) {
      final snapshot = await _firestore.collection('users').doc(user.uid).get();
      if (!snapshot.exists) {
        throw const WorkoutPlanException(
          'Finish your profile before creating a plan.',
        );
      }
      final profile = snapshot.data() ?? <String, dynamic>{};
      final setup = _asMap(profile['workoutSetup']);
      final training = _asMap(profile['trainingProfile']);
      final measurements = _asMap(profile['measurements']);
      _validateProfile(profile, setup, training);
      return _builder.build(
        setup: setup,
        training: training,
        measurements: measurements,
      );
    }
    if (!shareProfileWithGroq) {
      throw const WorkoutPlanException(
        'Please agree to share the listed training details before creating an AI plan.',
      );
    }

    final snapshot = await _firestore.collection('users').doc(user.uid).get();
    if (!snapshot.exists) {
      throw const WorkoutPlanException(
        'Finish your profile before creating a plan.',
      );
    }
    final profile = snapshot.data() ?? <String, dynamic>{};
    final setup = _asMap(profile['workoutSetup']);
    final training = _asMap(profile['trainingProfile']);
    final measurements = _asMap(profile['measurements']);
    _validateProfile(profile, setup, training);

    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const WorkoutPlanException(
        'Please sign in again to create your plan.',
      );
    }
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse(_groqWorkerUrl));
      request.headers
        ..set(HttpHeaders.authorizationHeader, 'Bearer $token')
        ..contentType = ContentType.json;
      request.write(jsonEncode({'shareProfileWithGroq': true}));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (response.statusCode == HttpStatus.tooManyRequests) {
        throw const WorkoutPlanException(
          'The free AI request limit has been reached. Please try again later.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (decoded is Map && decoded['error'] is String) {
          throw WorkoutPlanException(decoded['error'] as String);
        }
        throw const WorkoutPlanException(
          'The plan service is unavailable right now. Please try again later.',
        );
      }
      final result = decoded;
      if (result is! Map<String, dynamic> || result['plan'] is! Map) {
        throw const WorkoutPlanException(
          'The plan service returned an unreadable response. Please try again.',
        );
      }
      return {
        ...result,
        'baseline': measurements,
        'isLocalPlan': false,
      };
    } on WorkoutPlanException {
      rethrow;
    } on SocketException {
      throw const WorkoutPlanException(
        'Could not reach the plan service. Check your internet and try again.',
      );
    } on FormatException {
      throw const WorkoutPlanException(
        'The plan service returned an unreadable response. Please try again.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }

  void _validateProfile(
    Map<String, dynamic> profile,
    Map<String, dynamic> setup,
    Map<String, dynamic> training,
  ) {
    final days = setup['daysPerWeek'];
    if (setup['status'] != 'saved' ||
        days is! num ||
        days.toInt() < 1 ||
        days.toInt() > 7 ||
        days != days.toInt() ||
        setup['equipmentIds'] is! List ||
        (setup['equipmentIds'] as List).isEmpty) {
      throw const WorkoutPlanException(
        'Save your weekly schedule and equipment choices first.',
      );
    }
    const goals = {
      'build_lean_muscle',
      'gain_muscle_size',
      'reduce_body_fat',
      'body_recomposition',
      'improve_strength',
      'improve_endurance',
      'general_fitness',
    };
    if (!goals.contains(training['goal']) ||
        !{
          'beginner',
          'intermediate',
          'advanced',
        }.contains(training['experienceLevel'])) {
      throw const WorkoutPlanException(
        'Choose your training goal and experience level first.',
      );
    }
    if (training['safetyResponse'] != 'no_known_limitations' ||
        _hasItems(training['healthFlags']) ||
        _hasItems(training['accessNeeds'])) {
      throw const WorkoutPlanException(
        'We need professionally reviewed adaptations before making a plan for the health or access needs saved in your profile.',
      );
    }
    final birthDateValue = profile['dateOfBirth'];
    final birthDate = birthDateValue is Timestamp
        ? birthDateValue.toDate()
        : birthDateValue is DateTime
        ? birthDateValue
        : null;
    if (birthDate == null || _age(birthDate) < 18) {
      throw const WorkoutPlanException(
        'Plan generation is currently available for adults aged 18 and over.',
      );
    }
  }

  bool _hasItems(Object? value) => value is List && value.isNotEmpty;

  int _age(DateTime birthDate) {
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

}

class WorkoutPlanException implements Exception {
  const WorkoutPlanException(this.message);
  final String message;
  @override
  String toString() => message;
}
