import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../profile/data/profile_repository.dart';

class TrainingExperienceScreen extends StatefulWidget {
  const TrainingExperienceScreen({super.key});

  @override
  State<TrainingExperienceScreen> createState() =>
      _TrainingExperienceScreenState();
}

class _TrainingExperienceScreenState extends State<TrainingExperienceScreen> {
  static const _background = Color(0xFF0A0E13);
  static const _surface = Color(0xFF141C21);
  static const _mint = Color(0xFF40E6C2);
  static const _text = Color(0xFFF5F7FA);
  static const _muted = Color(0xFFA7B0BC);

  final _profiles = ProfileRepository();
  String _experience = 'beginner';
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  static const _levels = <_ExperienceLevel>[
    _ExperienceLevel(
      id: 'beginner',
      title: 'Beginner',
      detail: 'I’m new to training or getting back into it.',
      icon: Icons.directions_walk_rounded,
    ),
    _ExperienceLevel(
      id: 'intermediate',
      title: 'Some experience',
      detail: 'I’ve trained before and know the basics.',
      icon: Icons.fitness_center_rounded,
    ),
    _ExperienceLevel(
      id: 'advanced',
      title: 'Experienced',
      detail: 'I train regularly and know how to use most equipment.',
      icon: Icons.bolt_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadExperience();
  }

  Future<void> _loadExperience() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final training = await _profiles.getTrainingProfile(user.uid);
      final saved = training?['experienceLevel'];
      if (saved is String && _levels.any((level) => level.id == saved)) {
        _experience = saved;
      }
    } catch (_) {
      // Keep Beginner selected if an older profile has no saved level yet.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveAndContinue() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _error = 'You are signed out. Please sign in again.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await _profiles.saveTrainingExperience(
        uid: user.uid,
        experienceLevel: _experience,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save your choice. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        title: const Text('Training experience'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: 1,
            minHeight: 3,
            backgroundColor: _surface,
            valueColor: AlwaysStoppedAnimation<Color>(_mint),
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _mint))
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      children: [
                        const Text(
                          'How familiar are you with training?',
                          style: TextStyle(
                            color: _text,
                            fontSize: 27,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'This helps us choose a sensible starting point. You can change this later, and it does not affect which exercises you can choose.',
                          style: TextStyle(color: _muted, height: 1.45),
                        ),
                        const SizedBox(height: 21),
                        for (final level in _levels) ...[
                          _ExperienceCard(
                            level: level,
                            selected: _experience == level.id,
                            onTap: () => setState(() {
                              _experience = level.id;
                              _error = null;
                            }),
                          ),
                          const SizedBox(height: 11),
                        ],
                        const SizedBox(height: 5),
                        const Text(
                          'Not sure? Beginner is a good place to start.',
                          style: TextStyle(color: _muted, fontSize: 13),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFFF9EAA)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _saveAndContinue,
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: _background,
                                ),
                              )
                            : const Text('Save and continue'),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ExperienceLevel {
  const _ExperienceLevel({
    required this.id,
    required this.title,
    required this.detail,
    required this.icon,
  });

  final String id;
  final String title;
  final String detail;
  final IconData icon;
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final _ExperienceLevel level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFF40E6C2);
    const text = Color(0xFFF5F7FA);
    const muted = Color(0xFFA7B0BC);
    return Material(
      color: const Color(0xFF141C21),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected ? mint : const Color(0xFF303A46),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(level.icon, color: selected ? mint : muted, size: 23),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.title,
                      style: const TextStyle(
                        color: text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      level.detail,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? mint : muted,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
