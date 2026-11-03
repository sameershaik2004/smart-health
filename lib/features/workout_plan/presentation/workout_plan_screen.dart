import 'package:flutter/material.dart';

import '../data/workout_plan_repository.dart';

class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});
  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  static const _background = Color(0xFF0A0E13);
  static const _surface = Color(0xFF141C21);
  static const _mint = Color(0xFF40E6C2);
  static const _text = Color(0xFFF5F7FA);
  static const _muted = Color(0xFFA7B0BC);
  final _plans = WorkoutPlanRepository();
  bool _loading = false;
  bool _aiDataSharingAcknowledged = false;
  String? _error;
  Map<String, dynamic>? _plan;
  Map<String, dynamic> _baseline = const {};
  bool _isLocalPlan = false;

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _plans.generatePlan(
        shareProfileWithGroq: _aiDataSharingAcknowledged,
      );
      final raw = response['plan'];
      if (raw is! Map) {
        throw const FormatException('Invalid plan response');
      }
      if (mounted) {
        setState(() {
          _plan = Map<String, dynamic>.from(raw);
          _isLocalPlan = response['isLocalPlan'] == true;
          final rawBaseline = response['baseline'];
          _baseline = rawBaseline is Map
              ? Map<String, dynamic>.from(rawBaseline)
              : const {};
        });
      }
    } on WorkoutPlanException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'We could not create your plan. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final sessions = plan?['sessions'];
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        title: const Text('Your workout plan'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                if (plan == null) ...[
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF17312F),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: _mint,
                          size: 28,
                        ),
                        SizedBox(height: 18),
                        Text(
                          'Built around your training setup',
                          style: TextStyle(
                            color: _text,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 9),
                        Text(
                          'Your saved goal, experience, weekly schedule, and selected equipment shape your plan. Measurements are shown as a progress baseline.',
                          style: TextStyle(
                            color: Color(0xFFD0DED9),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Fitness guidance only, not medical advice. Start comfortably, use controlled technique, and stop if you feel pain or unusual symptoms.',
                      style: TextStyle(
                        color: _muted,
                        height: 1.45,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _plans.isLocalMode
                          ? 'Local personalization is on. The app reads your saved profile from Firebase and builds the plan on your device. Nothing is sent to an AI service, and the plan is not saved yet.'
                          : 'To create this AI draft, SmartHealth sends your goal, experience, schedule, equipment, age in years, and selected body measurements to Groq through our secure service. Your name, birth date, email, photo, and health or access selections are not sent.',
                      style: const TextStyle(
                        color: _muted,
                        height: 1.45,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (!_plans.isLocalMode) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: CheckboxListTile(
                        value: _aiDataSharingAcknowledged,
                        onChanged: _loading
                            ? null
                            : (value) => setState(
                                () => _aiDataSharingAcknowledged = value ?? false,
                              ),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: _mint,
                        title: const Text(
                          'I agree to send these details to Groq to create my plan.',
                          style: TextStyle(color: _text, fontSize: 13, height: 1.35),
                        ),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38211F),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFFFFC3B8),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _loading ||
                            (!_plans.isLocalMode && !_aiDataSharingAcknowledged)
                        ? null
                        : _generate,
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      _loading
                          ? 'Building your plan…'
                          : 'Create my workout plan',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _mint,
                      foregroundColor: const Color(0xFF06201C),
                      minimumSize: const Size.fromHeight(54),
                    ),
                  ),
                ] else ...[
                  if (_isLocalPlan)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF292A20),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF635F36)),
                      ),
                      child: const Text(
                        'PERSONALIZED LOCAL PLAN · Built from your saved profile on this device. No AI request was made.',
                        style: TextStyle(
                          color: Color(0xFFE8DFA0),
                          fontSize: 12,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Text(
                    plan['title']?.toString() ?? 'Your training plan',
                    style: const TextStyle(
                      color: _text,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan['summary']?.toString() ?? '',
                    style: const TextStyle(color: _muted, height: 1.5),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${plan['weeks'] ?? 4}-week draft',
                    style: const TextStyle(
                      color: _mint,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (plan['equipmentNames'] is List) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Available equipment: ${(plan['equipmentNames'] as List).join(', ')}',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (_baseline.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _MeasurementBaselineCard(measurements: _baseline),
                  ],
                  const SizedBox(height: 18),
                  if (sessions is List)
                    for (final session in sessions.whereType<Map>())
                      _SessionCard(session: Map<String, dynamic>.from(session)),
                  if (plan['safetyNotes'] is List &&
                      (plan['safetyNotes'] as List).isNotEmpty) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'A few reminders',
                      style: TextStyle(
                        color: _text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final note in (plan['safetyNotes'] as List))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${note.toString()}',
                          style: const TextStyle(
                            color: _muted,
                            height: 1.4,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Draft for general fitness use. Stop if something hurts and seek qualified guidance when needed.',
                      style: TextStyle(
                        color: _muted,
                        height: 1.45,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _generate,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Generate another draft'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _mint,
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});
  final Map<String, dynamic> session;

  @override
  Widget build(BuildContext context) {
    final exercises = session['exercises'];
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF141C21),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFF273338)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DAY ${session['day'] ?? ''} · ${session['focus'] ?? 'Training'}',
            style: const TextStyle(
              color: Color(0xFF40E6C2),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Warm-up: ${session['warmup'] ?? ''}',
            style: const TextStyle(
              color: Color(0xFFA7B0BC),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          if (exercises is List)
            for (final item in exercises.whereType<Map>())
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name']?.toString() ?? 'Exercise',
                      style: const TextStyle(
                        color: Color(0xFFF5F7FA),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item['isCardio'] == true
                          ? item['reps']?.toString() ?? ''
                          : '${item['sets']} sets · ${item['reps']} reps · ${item['restSeconds']} sec rest',
                      style: const TextStyle(
                        color: Color(0xFFB9C3C6),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      item['coachingCue']?.toString() ?? '',
                      style: const TextStyle(
                        color: Color(0xFF8F9C9F),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
          Text(
            'Cool-down: ${session['cooldown'] ?? ''}',
            style: const TextStyle(
              color: Color(0xFFA7B0BC),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementBaselineCard extends StatelessWidget {
  const _MeasurementBaselineCard({required this.measurements});
  final Map<String, dynamic> measurements;

  @override
  Widget build(BuildContext context) {
    const labels = <String, String>{
      'weight': 'Weight',
      'height': 'Height',
      'waist': 'Waist',
      'chest': 'Chest',
      'hips': 'Hips',
    };
    const units = <String, String>{
      'weight': 'kg',
      'height': 'cm',
      'waist': 'cm',
      'chest': 'cm',
      'hips': 'cm',
    };
    final entries = labels.entries
        .where((entry) => measurements[entry.key] != null)
        .toList();
    if (entries.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF141C21),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF273338)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR PROGRESS BASELINE',
            style: TextStyle(
              color: Color(0xFF40E6C2),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 9,
            children: [
              for (final entry in entries)
                Text(
                  '${entry.value}: ${measurements[entry.key]} ${units[entry.key]}',
                  style: const TextStyle(
                    color: Color(0xFFE2E9E8),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'These measurements help track changes over time. They are not used to guess exercise weights or medical needs. Check that your saved values match the measurement screen units (cm and kg).',
            style: TextStyle(
              color: Color(0xFFA7B0BC),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
