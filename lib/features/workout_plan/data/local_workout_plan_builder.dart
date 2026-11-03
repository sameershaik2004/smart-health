class LocalWorkoutPlanBuilder {
  const LocalWorkoutPlanBuilder();

  static const _equipmentNames = <String, String>{
    'chest_press_selectorized': 'Seated chest press',
    'chest_press_incline_selectorized': 'Incline chest press',
    'chest_press_decline_selectorized': 'Decline chest press',
    'chest_press_plate_loaded_flat': 'Plate-loaded chest press',
    'chest_press_plate_loaded_incline': 'Plate-loaded incline press',
    'pec_deck': 'Pec deck',
    'cable_functional_trainer': 'Cable trainer',
    'dumbbells': 'Dumbbells',
    'barbell_weight_plates': 'Barbell and plates',
    'flat_bench': 'Flat bench',
    'assisted_pullup_dip': 'Assisted pull-up / dip machine',
    'back_extension': 'Back extension',
    'chest_supported_row': 'Chest-supported row',
    'high_row': 'High row machine',
    'lat_pulldown': 'Lat pull-down',
    'lat_pullover': 'Lat pullover',
    'seated_cable_row': 'Seated cable row',
    't_bar_row': 'T-bar row',
    'kettlebell': 'Kettlebell',
    'power_rack': 'Power rack',
    'lateral_raise_plate_loaded': 'Plate-loaded lateral raise',
    'lateral_raise_selectorized': 'Lateral raise machine',
    'shoulder_press_plate_loaded': 'Plate-loaded shoulder press',
    'shoulder_press_selectorized': 'Shoulder press machine',
    'smith_machine': 'Smith machine',
    'adjustable_bench': 'Adjustable bench',
    'preacher_curl_bench': 'Preacher curl bench',
    'biceps_curl_machine': 'Biceps curl machine',
    'ez_curl_bar': 'EZ curl bar',
    'belt_squat': 'Belt squat',
    'glute_drive': 'Glute drive',
    'glute_kickback': 'Glute kickback machine',
    'hack_squat': 'Hack squat',
    'hip_abductor_adductor': 'Hip abductor / adductor',
    'leg_extension': 'Leg extension',
    'leg_press': 'Leg press',
    'lying_leg_curl': 'Lying leg curl',
    'seated_calf_raise': 'Seated calf raise',
    'standing_calf_raise': 'Standing calf raise',
    'abdominal_crunch': 'Abdominal crunch machine',
    'rotary_torso': 'Rotary torso machine',
    'decline_sit_up_bench': 'Decline sit-up bench',
    'exercise_mat': 'Exercise mat',
    'medicine_ball': 'Medicine ball',
    'stability_ball': 'Stability ball',
    'air_bike': 'Air bike',
    'elliptical': 'Elliptical',
    'indoor_cycling_bike': 'Indoor cycling bike',
    'recumbent_bike': 'Recumbent bike',
    'rowing_machine': 'Rowing machine',
    'stair_climber': 'Stair climber',
    'treadmill': 'Treadmill',
    'upright_bike': 'Upright bike',
    'resistance_bands': 'Resistance bands',
    'doorway_pull_up_bar': 'Doorway pull-up bar',
    'suspension_trainer': 'Suspension trainer',
    'jump_rope': 'Jump rope',
    'step_platform': 'Step platform',
    'foam_roller': 'Foam roller',
    'no_equipment': 'Bodyweight',
  };

  static const _movementChoices = <String, List<_Exercise>>{
    'push': [
      _Exercise(
        'chest_press_selectorized',
        'Machine chest press',
        'Keep the handles around mid-chest and press smoothly.',
      ),
      _Exercise(
        'chest_press_plate_loaded_flat',
        'Plate-loaded chest press',
        'Use a comfortable range and keep your shoulders relaxed.',
      ),
      _Exercise(
        'chest_press_incline_selectorized',
        'Incline chest press',
        'Keep your back supported and avoid locking your elbows.',
      ),
      _Exercise(
        'dumbbells',
        'Dumbbell floor press',
        'Start light and lower the weights under control.',
      ),
      _Exercise(
        'cable_functional_trainer',
        'Standing cable chest press',
        'Use a stable stance and move without twisting.',
      ),
      _Exercise(
        'no_equipment',
        'Incline push-up',
        'Choose a stable surface and keep the movement controlled.',
      ),
    ],
    'pull': [
      _Exercise(
        'lat_pulldown',
        'Lat pull-down',
        'Pull toward your upper chest without leaning far back.',
      ),
      _Exercise(
        'seated_cable_row',
        'Seated cable row',
        'Sit tall and draw your elbows back smoothly.',
      ),
      _Exercise(
        'chest_supported_row',
        'Chest-supported row',
        'Keep your chest supported and avoid jerking the handles.',
      ),
      _Exercise(
        'high_row',
        'High row machine',
        'Use a controlled range and keep your shoulders comfortable.',
      ),
      _Exercise(
        'assisted_pullup_dip',
        'Assisted pull-up',
        'Choose enough assistance to keep each repetition smooth.',
      ),
      _Exercise(
        'dumbbells',
        'Supported dumbbell row',
        'Brace one hand on a stable bench and row without twisting.',
      ),
      _Exercise(
        'resistance_bands',
        'Resistance-band row',
        'Anchor the band securely and keep tension controlled.',
      ),
    ],
    'squat': [
      _Exercise(
        'leg_press',
        'Leg press',
        'Use a comfortable depth and keep your feet planted.',
      ),
      _Exercise(
        'hack_squat',
        'Hack squat machine',
        'Use a comfortable range and keep your back supported.',
      ),
      _Exercise(
        'belt_squat',
        'Belt squat',
        'Stay balanced and move at a steady pace.',
      ),
      _Exercise(
        'leg_extension',
        'Leg extension',
        'Use a light, controlled range and avoid snapping the knees straight.',
      ),
      _Exercise(
        'dumbbells',
        'Goblet squat',
        'Hold a light dumbbell close and use a comfortable depth.',
      ),
      _Exercise(
        'smith_machine',
        'Supported squat',
        'Set the bar safely and use a comfortable range.',
      ),
      _Exercise(
        'no_equipment',
        'Sit-to-stand',
        'Use a stable chair and stand at a controlled pace.',
      ),
    ],
    'hinge': [
      _Exercise(
        'glute_drive',
        'Glute drive machine',
        'Keep the movement smooth and avoid over-arching your back.',
      ),
      _Exercise(
        'lying_leg_curl',
        'Lying leg curl',
        'Use a manageable load and lower the pad slowly.',
      ),
      _Exercise(
        'dumbbells',
        'Dumbbell hip hinge',
        'Keep the weights close and stop at a comfortable range.',
      ),
      _Exercise(
        'kettlebell',
        'Kettlebell deadlift from blocks',
        'Keep the bell close and use a raised start if needed.',
      ),
      _Exercise(
        'back_extension',
        'Back extension',
        'Move through the hips and stop when your body is in a comfortable line.',
      ),
      _Exercise(
        'no_equipment',
        'Glute bridge',
        'Lift smoothly without forcing your lower back.',
      ),
    ],
    'shoulder': [
      _Exercise(
        'shoulder_press_selectorized',
        'Shoulder press machine',
        'Use a comfortable range and keep your back supported.',
      ),
      _Exercise(
        'shoulder_press_plate_loaded',
        'Plate-loaded shoulder press',
        'Start light and press smoothly without arching.',
      ),
      _Exercise(
        'lateral_raise_selectorized',
        'Lateral raise machine',
        'Raise only as high as feels comfortable.',
      ),
      _Exercise(
        'lateral_raise_plate_loaded',
        'Lateral raise machine',
        'Use a light load and avoid swinging.',
      ),
      _Exercise(
        'dumbbells',
        'Dumbbell lateral raise',
        'Use light weights and a small, controlled range.',
      ),
      _Exercise(
        'cable_functional_trainer',
        'Cable lateral raise',
        'Use light resistance and move smoothly.',
      ),
      _Exercise(
        'resistance_bands',
        'Band pull-apart',
        'Keep the band light and your shoulders relaxed.',
      ),
    ],
    'core': [
      _Exercise(
        'abdominal_crunch',
        'Abdominal crunch machine',
        'Use a light load and move without pulling on your neck.',
      ),
      _Exercise(
        'exercise_mat',
        'Dead bug',
        'Keep the movement small and breathe normally.',
      ),
      _Exercise('no_equipment', 'Bird dog', 'Move slowly and stay balanced.'),
      _Exercise(
        'cable_functional_trainer',
        'Standing cable hold',
        'Use a light load and resist turning your body.',
      ),
    ],
    'arms': [
      _Exercise(
        'biceps_curl_machine',
        'Biceps curl machine',
        'Keep your upper arms supported and lower slowly.',
      ),
      _Exercise(
        'preacher_curl_bench',
        'Preacher curl',
        'Use a comfortable range and avoid bouncing.',
      ),
      _Exercise(
        'dumbbells',
        'Dumbbell curl',
        'Keep your elbows near your sides and move smoothly.',
      ),
      _Exercise(
        'cable_functional_trainer',
        'Cable triceps press-down',
        'Keep your elbows near your sides.',
      ),
      _Exercise(
        'assisted_pullup_dip',
        'Assisted dip',
        'Use generous assistance and stop if your shoulders feel uncomfortable.',
      ),
      _Exercise(
        'resistance_bands',
        'Band triceps press-down',
        'Anchor the band securely and keep the motion smooth.',
      ),
    ],
    'cardio': [
      _Exercise(
        'treadmill',
        'Comfortable treadmill walk',
        'Choose a pace where you can still speak in short sentences.',
      ),
      _Exercise(
        'elliptical',
        'Easy elliptical',
        'Use a comfortable pace and range.',
      ),
      _Exercise(
        'rowing_machine',
        'Easy rowing',
        'Keep the stroke light and controlled.',
      ),
      _Exercise(
        'upright_bike',
        'Easy stationary cycling',
        'Choose a light resistance and comfortable cadence.',
      ),
      _Exercise(
        'recumbent_bike',
        'Easy recumbent cycling',
        'Use a comfortable seat position and light resistance.',
      ),
      _Exercise(
        'indoor_cycling_bike',
        'Easy indoor cycling',
        'Keep resistance light and cadence comfortable.',
      ),
      _Exercise(
        'air_bike',
        'Easy air-bike intervals',
        'Keep the effort gentle and recover fully between short intervals.',
      ),
      _Exercise(
        'no_equipment',
        'Brisk walk',
        'Choose a comfortable route and pace.',
      ),
    ],
  };

  Map<String, dynamic> build({
    required Map<String, dynamic> setup,
    required Map<String, dynamic> training,
    required Map<String, dynamic> measurements,
  }) {
    final goal = training['goal']?.toString() ?? 'general_fitness';
    final experience = training['experienceLevel']?.toString() ?? 'beginner';
    final days = (setup['daysPerWeek'] as num?)?.toInt() ?? 3;
    final ids = (setup['equipmentIds'] is List)
        ? (setup['equipmentIds'] as List).whereType<String>().toSet()
        : <String>{};
    final sets = experience == 'beginner' ? 2 : 3;
    final reps = switch (goal) {
      'improve_strength' => experience == 'beginner' ? '6–8' : '5–8',
      'improve_endurance' => '12–15',
      'build_lean_muscle' || 'gain_muscle_size' => '8–12',
      'reduce_body_fat' => '8–12',
      'body_recomposition' => '8–12',
      _ => '8–12',
    };
    final goalName = _goalName(goal);
    final location = setup['trainingLocation'] == 'home' ? 'home' : 'gym';
    final sessions = <Map<String, dynamic>>[];

    for (var index = 0; index < days; index++) {
      final categories = _categoriesFor(index, days, experience, goal);
      final exerciseRecords = <Map<String, dynamic>>[];
      final seen = <String>{};
      for (final category in categories) {
        final exercise = _choose(category, ids, index);
        if (exercise == null || !seen.add(exercise.name)) continue;
        final categoryReps = category == 'cardio'
            ? goal == 'improve_endurance'
                  ? '15–20 minutes at a steady, conversational pace'
                  : '8–12 minutes at a comfortable pace'
            : reps;
        exerciseRecords.add({
          'name': exercise.name,
          'equipmentId': exercise.equipmentId,
          'equipmentName':
              _equipmentNames[exercise.equipmentId] ?? 'Bodyweight',
          'isCardio': category == 'cardio',
          'sets': category == 'cardio' ? 1 : sets,
          'reps': categoryReps,
          'restSeconds': category == 'cardio'
              ? 0
              : goal == 'improve_strength'
              ? 120
              : (goal == 'improve_endurance' || goal == 'reduce_body_fat')
              ? 60
              : 75,
          'coachingCue': exercise.cue,
        });
      }
      final isRecovery = index >= _resistanceDays(days, experience);
      sessions.add({
        'day': index + 1,
        'focus': _focusFor(index, days, isRecovery),
        'warmup': 'Begin with 5 minutes of easy movement, then rehearse the first movement with a very light effort.',
        'exercises': exerciseRecords,
        'cooldown': 'Finish with a few easy minutes and let your breathing return to normal.',
        'recoveryDay': isRecovery,
      });
    }

    final baseline = <String, String>{};
    for (final key in ['weight', 'height', 'waist', 'chest', 'hips']) {
      final value = measurements[key]?.toString().trim();
      if (value != null && value.isNotEmpty && double.tryParse(value) != null) {
        baseline[key] = value;
      }
    }
    final equipmentLabels =
        ids.map((id) => _equipmentNames[id]).whereType<String>().toList()
          ..sort();
    final noLowerBodyEquipment = !ids.any(
      (id) => const {
        'leg_press',
        'hack_squat',
        'belt_squat',
        'smith_machine',
        'barbell_weight_plates',
        'dumbbells',
        'kettlebell',
      }.contains(id),
    );
    final notes = <String>[
      'Choose a load that lets you finish each set with steady technique and a few comfortable repetitions left.',
      'When every set feels controlled at the top of the rep range, increase resistance by a small amount next time.',
      'Stop if you feel pain or unusual symptoms. This plan is general fitness guidance, not medical care.',
      if (noLowerBodyEquipment) 'No lower-body resistance equipment was selected, so lower-body options use bodyweight.',
    ];

    return {
      'planId': 'local-${DateTime.now().millisecondsSinceEpoch}',
      'isPreview': false,
      'isLocalPlan': true,
      'baseline': baseline,
      'plan': {
        'title': '$goalName · $days days per week',
        'summary':
            'Built for your $experience experience level and ${location == 'home' ? 'home' : 'gym'} setup. Exercises are selected from your saved equipment; your measurements are kept as a progress baseline.',
        'weeks': 4,
        'goal': goal,
        'experienceLevel': experience,
        'daysPerWeek': days,
        'trainingLocation': location,
        'equipmentNames': equipmentLabels,
        'sessions': sessions,
        'safetyNotes': notes,
      },
    };
  }

  List<String> _categoriesFor(
    int index,
    int days,
    String experience,
    String goal,
  ) {
    final resistanceDays = _resistanceDays(days, experience);
    if (index >= resistanceDays) return ['cardio', 'core'];
    final addCardio = goal == 'reduce_body_fat' || goal == 'improve_endurance';
    if (days <= 3) {
      const splits = [
        ['squat', 'push', 'pull', 'hinge', 'core'],
        ['hinge', 'pull', 'push', 'squat', 'shoulder'],
        ['squat', 'push', 'pull', 'shoulder', 'core'],
      ];
      return [...splits[index % splits.length], if (addCardio) 'cardio'];
    }
    const split = [
      ['push', 'pull', 'shoulder', 'arms', 'core'],
      ['squat', 'hinge', 'squat', 'core'],
      ['push', 'pull', 'shoulder', 'arms', 'core'],
      ['squat', 'hinge', 'squat', 'core'],
    ];
    return [...split[index % split.length], if (addCardio) 'cardio'];
  }

  int _resistanceDays(int days, String experience) {
    if (days <= 3) return days;
    return experience == 'beginner' ? 3 : 4;
  }

  String _focusFor(int index, int days, bool recovery) {
    if (recovery) return 'Easy conditioning and core';
    if (days <= 3) return 'Full body · ${String.fromCharCode(65 + index)}';
    return index.isEven ? 'Upper body' : 'Lower body';
  }

  _Exercise? _choose(String category, Set<String> ids, int offset) {
    final choices = _movementChoices[category];
    if (choices == null || choices.isEmpty) return null;
    final available = choices
        .where(
          (exercise) =>
              exercise.equipmentId == 'no_equipment' ||
              ids.contains(exercise.equipmentId),
        )
        .toList();
    if (available.isEmpty) return null;
    return available[offset % available.length];
  }

  String _goalName(String goal) => switch (goal) {
    'build_lean_muscle' => 'Lean muscle',
    'gain_muscle_size' => 'Muscle building',
    'reduce_body_fat' => 'Fitness and fat loss',
    'body_recomposition' => 'Body recomposition',
    'improve_strength' => 'Strength',
    'improve_endurance' => 'Endurance',
    _ => 'General fitness',
  };
}

class _Exercise {
  const _Exercise(this.equipmentId, this.name, this.cue);
  final String equipmentId;
  final String name;
  final String cue;
}
