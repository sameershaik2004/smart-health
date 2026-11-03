import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../screens/measurement_setup_screen.dart';
import '../../auth/data/auth_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../workout_setup/presentation/workout_preferences_screen.dart';
import '../../workout_plan/presentation/workout_plan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user, required this.profile});

  final User user;
  final Map<String, dynamic> profile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  static const _background = Color(0xFF0A0E13);
  static const _surface = Color(0xFF141C21);
  static const _mint = Color(0xFF40E6C2);
  static const _text = Color(0xFFF5F7FA);
  static const _muted = Color(0xFFA7B0BC);

  final _profiles = ProfileRepository();
  bool _checkedReminderThisSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkWeeklyReminder());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkedReminderThisSession = false;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _checkWeeklyReminder(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile['measurementsUpdatedAt'] !=
            widget.profile['measurementsUpdatedAt'] ||
        oldWidget.profile['measurementReminderSnoozedUntil'] !=
            widget.profile['measurementReminderSnoozedUntil']) {
      _checkedReminderThisSession = false;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _checkWeeklyReminder(),
      );
    }
  }

  DateTime? _dateValue(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Future<void> _checkWeeklyReminder() async {
    if (!mounted || _checkedReminderThisSession) return;
    _checkedReminderThisSession = true;

    final lastUpdated = _dateValue(widget.profile['measurementsUpdatedAt']);
    if (lastUpdated == null ||
        DateTime.now().difference(lastUpdated).inDays < 7) {
      return;
    }
    final snoozedUntil = _dateValue(
      widget.profile['measurementReminderSnoozedUntil'],
    );
    if (snoozedUntil != null && snoozedUntil.isAfter(DateTime.now())) return;

    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: _surface,
          icon: const Icon(Icons.straighten_rounded, color: _mint),
          title: const Text('Your weekly check-in is due'),
          content: const Text(
            'It has been a week since your last measurements. Update them to keep your progress history current, or snooze this reminder until tomorrow.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 'snooze'),
              child: const Text('Remind me tomorrow'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, 'update'),
              child: const Text('Update now'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;

    if (action == 'snooze') {
      try {
        await _profiles.snoozeMeasurementReminder(
          uid: widget.user.uid,
          until: DateTime.now().add(const Duration(days: 1)),
        );
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not snooze the reminder. Please try again.'),
            ),
          );
        }
      }
    } else if (action == 'update') {
      await _editMeasurements();
    }
  }

  Future<void> _signOut() async {
    try {
      await AuthRepository().signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> _openWorkoutSetup() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const WorkoutPreferencesScreen()),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your workout preferences are saved.')),
      );
    }
  }

  Future<void> _openWorkoutPlan() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const WorkoutPlanScreen()),
    );
  }

  Future<void> _editMeasurements() async {
    final raw = widget.profile['measurements'];
    final values = raw is Map
        ? raw.map<String, String>(
            (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
          )
        : <String, String>{};
    final guide =
        values['measurementGuide'] ??
        widget.profile['gender']?.toString() ??
        'male';

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MeasurementSetupScreen(
          initialGuide: guide,
          initialMeasurements: values,
          onComplete: (measurements) => _profiles.saveMeasurements(
            uid: widget.user.uid,
            measurements: measurements,
          ),
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your measurements have been updated.')),
      );
    }
  }

  String get _name {
    final saved = widget.profile['name']?.toString().trim();
    if (saved != null && saved.isNotEmpty) return saved;
    final googleName = widget.user.displayName?.trim();
    return googleName == null || googleName.isEmpty ? 'there' : googleName;
  }

  Map<String, dynamic>? get _setup {
    final setup = widget.profile['workoutSetup'];
    if (setup is Map<String, dynamic>) return setup;
    if (setup is Map) return Map<String, dynamic>.from(setup);
    return null;
  }

  String _goalName(Object? goal) => switch (goal) {
    'build_lean_muscle' => 'Lean muscle',
    'gain_muscle_size' => 'Build muscle size',
    'reduce_body_fat' => 'Reduce body fat',
    'body_recomposition' => 'Body recomposition',
    'improve_strength' => 'Get stronger',
    'improve_endurance' => 'Improve endurance',
    'general_fitness' => 'General fitness',
    _ => 'Choose your goal',
  };

  @override
  Widget build(BuildContext context) {
    final setup = _setup;
    final configured = setup?['status'] == 'saved';
    final days = setup?['daysPerWeek'];
    final location = setup?['trainingLocation'] == 'home' ? 'Home' : 'Gym';
    final rawEquipment = setup?['equipmentIds'];
    final equipmentCount = rawEquipment is List ? rawEquipment.length : 0;
    final training = widget.profile['trainingProfile'];
    final goal = training is Map ? training['goal'] : null;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        title: const Text('SmartHealth'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR SPACE',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Hi, $_name',
                            style: const TextStyle(
                              color: _text,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _InitialsAvatar(name: _name),
                  ],
                ),
                const SizedBox(height: 24),
                _TrainingProfileCard(
                  configured: configured,
                  goal: _goalName(goal),
                  days: days,
                  location: location,
                  equipmentCount: equipmentCount,
                  onTap: _openWorkoutSetup,
                ),
                const SizedBox(height: 14),
                _PlanCard(
                  configured: configured,
                  goal: _goalName(goal),
                  days: days,
                  location: location,
                  equipmentCount: equipmentCount,
                  onTap: _openWorkoutPlan,
                ),
                const SizedBox(height: 28),
                const Text(
                  'More for your routine',
                  style: TextStyle(
                    color: _text,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 9),
                const _ComingSoonRow(
                  icon: Icons.restaurant_rounded,
                  title: 'Meal prep',
                  subtitle: 'Food ideas shaped around your preferences',
                ),
                const _ComingSoonRow(
                  icon: Icons.monitor_heart_rounded,
                  title: 'Post-workout check-in',
                  subtitle: 'Record soreness and how your session felt',
                ),
                const _ComingSoonRow(
                  icon: Icons.accessibility_new_rounded,
                  title: 'Posture guide',
                  subtitle: 'Learn setup cues for common exercises',
                ),
                const SizedBox(height: 27),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Progress',
                        style: TextStyle(
                          color: _text,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Text(
                      'WEEKLY CHECK-IN',
                      style: TextStyle(
                        color: _mint.withValues(alpha: 0.9),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MeasurementCard(
                  lastUpdated: _dateValue(
                    widget.profile['measurementsUpdatedAt'],
                  ),
                  onTap: _editMeasurements,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final initials = parts.take(2).map((part) => part[0].toUpperCase()).join();
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF18332F),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF31534E)),
      ),
      child: Text(
        initials.isEmpty ? 'S' : initials,
        style: const TextStyle(
          color: Color(0xFF40E6C2),
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TrainingProfileCard extends StatelessWidget {
  const _TrainingProfileCard({
    required this.configured,
    required this.goal,
    required this.days,
    required this.location,
    required this.equipmentCount,
    required this.onTap,
  });

  final bool configured;
  final String goal;
  final Object? days;
  final String location;
  final int equipmentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF141C21),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A393B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'YOUR TRAINING PROFILE',
                  style: TextStyle(
                    color: Color(0xFFA7B0BC),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.25,
                  ),
                ),
              ),
              Icon(
                Icons.tune_rounded,
                color: const Color(0xFF40E6C2).withValues(alpha: 0.9),
                size: 19,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            configured ? goal : 'Set your training preferences',
            style: const TextStyle(
              color: Color(0xFFF5F7FA),
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            configured
                ? '$days days each week · $location · $equipmentCount equipment choices'
                : 'Choose your goal, training days, and available equipment.',
            style: const TextStyle(
              color: Color(0xFFA7B0BC),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF40E6C2),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: Text(configured ? 'Edit training setup' : 'Start setup'),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.configured,
    required this.goal,
    required this.days,
    required this.location,
    required this.equipmentCount,
    required this.onTap,
  });

  final bool configured;
  final String goal;
  final Object? days;
  final String location;
  final int equipmentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF17312F),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              const Positioned(
                right: -7,
                bottom: -20,
                child: Icon(
                  Icons.fitness_center_rounded,
                  size: 104,
                  color: Color(0x183FFFE0),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_graph_rounded,
                        color: Color(0xFF40E6C2),
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'UP NEXT',
                        style: TextStyle(
                          color: const Color(0xFF40E6C2)
                              .withValues(alpha: 0.95),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'A plan built around you.',
                    style: TextStyle(
                      color: Color(0xFFF5F7FA),
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    configured
                        ? '$goal · $days days · $location · $equipmentCount equipment choices'
                        : 'Your goal, schedule, and equipment will shape your training plan.',
                    style: const TextStyle(
                      color: Color(0xFFD0DED9),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x2540E6C2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      'PERSONALIZED AI DRAFT',
                      style: TextStyle(
                        color: Color(0xFFB8F3E6),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.75,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonRow extends StatelessWidget {
  const _ComingSoonRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF263034))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF192326),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: const Color(0xFFA4B4B2), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFF0F3F2),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF9DAAA9),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'SOON',
            style: TextStyle(
              color: Color(0xFF8C9A98),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  const _MeasurementCard({required this.lastUpdated, required this.onTap});

  final DateTime? lastUpdated;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = lastUpdated == null
        ? 'Start your measurement history'
        : 'Last check-in ${lastUpdated!.day}/${lastUpdated!.month}/${lastUpdated!.year}';
    return Material(
      color: const Color(0xFF141C21),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              const Icon(
                Icons.straighten_rounded,
                color: Color(0xFF40E6C2),
                size: 22,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Body measurements',
                      style: TextStyle(
                        color: Color(0xFFF5F7FA),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFA7B0BC),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFFA7B0BC),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
