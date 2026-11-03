import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../profile/data/profile_repository.dart';
import 'training_experience_screen.dart';

class TrainingGoalSafetyScreen extends StatefulWidget {
  const TrainingGoalSafetyScreen({super.key});

  @override
  State<TrainingGoalSafetyScreen> createState() =>
      _TrainingGoalSafetyScreenState();
}

class _TrainingGoalSafetyScreenState extends State<TrainingGoalSafetyScreen> {
  static const _background = Color(0xFF0A0E13);
  static const _surface = Color(0xFF131A22);
  static const _mint = Color(0xFF40E6C2);
  static const _muted = Color(0xFFA7B0BC);

  static const _goals = <_GoalOption>[
    _GoalOption(
      id: 'build_lean_muscle',
      title: 'Lean muscle',
      subtitle: 'Build definition and strength',
      icon: Icons.fitness_center_rounded,
    ),
    _GoalOption(
      id: 'gain_muscle_size',
      title: 'Build muscle size',
      subtitle: 'Grow muscle and strength',
      icon: Icons.bolt_rounded,
    ),
    _GoalOption(
      id: 'reduce_body_fat',
      title: 'Reduce body fat',
      subtitle: 'Work toward gradual fat loss',
      icon: Icons.monitor_weight_outlined,
    ),
    _GoalOption(
      id: 'body_recomposition',
      title: 'Body recomposition',
      subtitle: 'Build muscle while reducing fat',
      icon: Icons.autorenew_rounded,
    ),
    _GoalOption(
      id: 'improve_strength',
      title: 'Get stronger',
      icon: Icons.sports_gymnastics_rounded,
    ),
    _GoalOption(
      id: 'improve_endurance',
      title: 'Improve endurance',
      icon: Icons.directions_run_rounded,
    ),
    _GoalOption(
      id: 'general_fitness',
      title: 'General fitness',
      icon: Icons.favorite_rounded,
    ),
  ];

  static const _healthOptions = <_TagOption>[
    _TagOption('current_injury', 'Current or recent injury'),
    _TagOption('joint_condition', 'Joint or muscle condition'),
    _TagOption('back_spine', 'Back or spine condition'),
    _TagOption('cardiac_condition', 'Heart or cardiac condition'),
    _TagOption('blood_pressure', 'Blood pressure condition'),
    _TagOption('respiratory_condition', 'Breathing condition'),
    _TagOption('other_health_condition', 'Another health condition'),
  ];

  static const _accessOptions = <_TagOption>[
    _TagOption('mobility', 'Mobility adaptation'),
    _TagOption('wheelchair', 'Wheelchair or seated training'),
    _TagOption('limb_difference', 'Limb difference'),
    _TagOption('balance', 'Balance or coordination'),
    _TagOption('vision', 'Vision adaptation'),
    _TagOption('hearing', 'Hearing adaptation'),
    _TagOption('other_access_need', 'Another access need'),
  ];

  final _profileRepository = ProfileRepository();
  final Set<String> _healthFlags = <String>{};
  final Set<String> _accessNeeds = <String>{};

  String _selectedGender = 'male';
  String? _goal;
  String? _safetyResponse;
  bool _acknowledged = false;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadExistingTrainingProfile();
  }

  Future<void> _loadExistingTrainingProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final profile = await _profileRepository.getProfile(user.uid);
      final data = await _profileRepository.getTrainingProfile(user.uid);
      final gender = profile?['gender']?.toString().toLowerCase();
      if (data != null && mounted) {
        setState(() {
          _selectedGender = gender == 'female' ? 'female' : 'male';
          _goal = data['goal'] as String?;
          _safetyResponse = data['safetyResponse'] as String?;
          _healthFlags.addAll(_readStringList(data['healthFlags']));
          _accessNeeds.addAll(_readStringList(data['accessNeeds']));
          _acknowledged = data['safetyNoticeAcknowledged'] == true;
        });
      } else if (mounted) {
        setState(() {
          _selectedGender = gender == 'female' ? 'female' : 'male';
        });
      }
    } catch (error, stackTrace) {
      debugPrint('Could not load training profile: $error\n$stackTrace');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<String> _readStringList(Object? value) {
    return value is List ? value.whereType<String>().toList() : <String>[];
  }

  void _selectSafetyResponse(String response) {
    setState(() {
      _safetyResponse = response;
      _errorMessage = null;
      if (response != 'adapt_my_plan') {
        _healthFlags.clear();
      }
    });
  }

  void _toggleOption(Set<String> values, String id) {
    setState(() {
      if (!values.add(id)) values.remove(id);
      _errorMessage = null;
    });
  }

  Future<void> _saveAndContinue() async {
    if (_goal == null) {
      setState(() => _errorMessage = 'Choose a training goal to continue.');
      return;
    }
    if (_safetyResponse == null) {
      setState(() => _errorMessage = 'Choose one safety response to continue.');
      return;
    }
    if (_safetyResponse == 'adapt_my_plan' &&
        _healthFlags.isEmpty &&
        _accessNeeds.isEmpty) {
      setState(() {
        _errorMessage =
            'Choose an item to adapt for, or select “Prefer not to say”.';
      });
      return;
    }
    if (!_acknowledged) {
      setState(
        () => _errorMessage = 'Please review and acknowledge the safety note.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(
        () => _errorMessage = 'You are signed out. Please sign in again.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _profileRepository.saveTrainingProfile(
        uid: user.uid,
        goal: _goal!,
        safetyResponse: _safetyResponse!,
        healthFlags: _healthFlags.toList(),
        accessNeeds: _accessNeeds.toList(),
        safetyNoticeAcknowledged: _acknowledged,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement<bool, bool>(
          MaterialPageRoute<bool>(
            builder: (_) => const TrainingExperienceScreen(),
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Training profile save failed: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not save your choices. Check your connection and try again.';
        });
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
        foregroundColor: Colors.white,
        title: const Text('Your training profile'),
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
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      children: [
                        const Text(
                          'What are you working toward?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Choose the goal that feels right for you. You can change it later.',
                          style: TextStyle(color: _muted, height: 1.45),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Your answers are saved with your profile and used to tailor workout guidance. You can choose “Prefer not to say” for health details.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _goals
                              .where((goal) => goal.hasImage)
                              .length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.82,
                              ),
                          itemBuilder: (context, index) {
                            final visualGoals = _goals
                                .where((goal) => goal.hasImage)
                                .toList(growable: false);
                            final goal = visualGoals[index];
                            return _GoalCard(
                              option: goal,
                              imageAsset: goal.imageAsset(_selectedGender),
                              selected: _goal == goal.id,
                              onTap: () => setState(() {
                                _goal = goal.id;
                                _errorMessage = null;
                              }),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Or focus on performance',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _goals
                              .where((goal) => !goal.hasImage)
                              .map(
                                (goal) => ChoiceChip(
                                  label: Text(goal.title),
                                  selected: _goal == goal.id,
                                  onSelected: (_) => setState(() {
                                    _goal = goal.id;
                                    _errorMessage = null;
                                  }),
                                  selectedColor: const Color(0xFF142923),
                                  backgroundColor: _surface,
                                  side: BorderSide(
                                    color: _goal == goal.id
                                        ? _mint
                                        : const Color(0xFF303944),
                                  ),
                                  labelStyle: TextStyle(
                                    color: _goal == goal.id
                                        ? _mint
                                        : Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                              .toList(growable: false),
                        ),
                        const SizedBox(height: 26),
                        const Text(
                          'Anything we should adapt for?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'This helps us avoid suggesting options that may not suit you. Sharing details is optional.',
                          style: TextStyle(color: _muted, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        _ResponseCard(
                          title: 'No known limitations',
                          subtitle: 'Nothing to adapt for right now',
                          selected: _safetyResponse == 'no_known_limitations',
                          onTap: () =>
                              _selectSafetyResponse('no_known_limitations'),
                        ),
                        const SizedBox(height: 9),
                        _ResponseCard(
                          title: 'Yes, adapt my plan',
                          subtitle:
                              'Choose any conditions or access needs below',
                          selected: _safetyResponse == 'adapt_my_plan',
                          onTap: () => _selectSafetyResponse('adapt_my_plan'),
                        ),
                        const SizedBox(height: 9),
                        _ResponseCard(
                          title: 'Prefer not to say',
                          subtitle:
                              'You can continue without sharing these details',
                          selected: _safetyResponse == 'prefer_not_to_say',
                          onTap: () =>
                              _selectSafetyResponse('prefer_not_to_say'),
                        ),
                        if (_safetyResponse == 'adapt_my_plan') ...[
                          const SizedBox(height: 20),
                          const _SectionHeading('Health factors'),
                          const SizedBox(height: 8),
                          const Text(
                            'Select any that apply. This is not a diagnosis.',
                            style: TextStyle(color: _muted, fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          _OptionChips(
                            options: _healthOptions,
                            selected: _healthFlags,
                            onTap: (id) => _toggleOption(_healthFlags, id),
                          ),
                          const SizedBox(height: 20),
                        ],
                        const _SectionHeading(
                          'Access and exercise adaptations',
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Optional. Select anything you would like us to consider.',
                          style: TextStyle(color: _muted, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        _OptionChips(
                          options: _accessOptions,
                          selected: _accessNeeds,
                          onTap: (id) => _toggleOption(_accessNeeds, id),
                        ),
                        const SizedBox(height: 18),
                        _SafetyNote(
                          acknowledged: _acknowledged,
                          onChanged: (value) => setState(() {
                            _acknowledged = value ?? false;
                            _errorMessage = null;
                          }),
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 14),
                          _InlineError(message: _errorMessage!),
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
                        style: FilledButton.styleFrom(
                          backgroundColor: _mint,
                          foregroundColor: _background,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: _background,
                                ),
                              )
                            : const Text(
                                'Save and continue',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoalOption {
  const _GoalOption({
    required this.id,
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String id;
  final String title;
  final IconData icon;
  final String? subtitle;

  bool get hasImage => const {
    'build_lean_muscle',
    'gain_muscle_size',
    'reduce_body_fat',
    'body_recomposition',
  }.contains(id);

  String? imageAsset(String gender) {
    final goalAsset = switch (id) {
      'build_lean_muscle' => 'goal_lean_muscle',
      'gain_muscle_size' => 'goal_bulk_muscle',
      'reduce_body_fat' => 'goal_fat_loss',
      'body_recomposition' => 'goal_recomposition',
      _ => null,
    };
    return goalAsset == null
        ? null
        : 'assets/images/goals/${goalAsset}_${gender == 'female' ? 'female' : 'male'}.png';
  }
}

class _TagOption {
  const _TagOption(this.id, this.label);

  final String id;
  final String label;
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.option,
    required this.imageAsset,
    required this.selected,
    required this.onTap,
  });

  final _GoalOption option;
  final String? imageAsset;
  final bool selected;
  final VoidCallback onTap;

  static const _mint = Color(0xFF40E6C2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: option.title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF142923) : const Color(0xFF131A22),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: selected ? _mint : const Color(0xFF303944),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: ColoredBox(
                    color: const Color(0xFF0D131A),
                    child: SizedBox.expand(
                      child: imageAsset == null
                          ? Icon(
                              option.icon,
                              color: selected ? _mint : Colors.white70,
                              size: 42,
                            )
                          : Image.asset(
                              imageAsset!,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    option.icon,
                                    color: selected ? _mint : Colors.white70,
                                    size: 42,
                                  ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                option.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (option.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  option.subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFA7B0BC),
                    fontSize: 10,
                    height: 1.25,
                  ),
                ),
              ],
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selected ? 'Selected' : 'Tap to select',
                      style: TextStyle(
                        color: selected ? _mint : const Color(0xFFA7B0BC),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle, color: _mint, size: 17),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponseCard extends StatelessWidget {
  const _ResponseCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFF40E6C2);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF142923) : const Color(0xFF131A22),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: selected ? mint : const Color(0xFF303944)),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? mint : const Color(0xFFA7B0BC),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFFA7B0BC),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _OptionChips extends StatelessWidget {
  const _OptionChips({
    required this.options,
    required this.selected,
    required this.onTap,
  });

  final List<_TagOption> options;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFF40E6C2);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final isSelected = selected.contains(option.id);
        return FilterChip(
          label: Text(option.label),
          selected: isSelected,
          onSelected: (_) => onTap(option.id),
          showCheckmark: true,
          checkmarkColor: mint,
          labelStyle: TextStyle(
            color: isSelected ? mint : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: const Color(0xFF131A22),
          selectedColor: mint.withValues(alpha: 0.13),
          side: BorderSide(color: isSelected ? mint : const Color(0xFF303944)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        );
      }).toList(),
    );
  }
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote({required this.acknowledged, required this.onChanged});

  final bool acknowledged;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFF40E6C2);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF131A22),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF303944)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'A note about safety',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          const Text(
            'SmartHealth provides general fitness guidance. It does not diagnose injuries or replace medical care. If a health condition or injury may affect exercise, seek advice from a qualified professional before starting.',
            style: TextStyle(
              color: Color(0xFFA7B0BC),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 5),
          CheckboxListTile(
            value: acknowledged,
            onChanged: onChanged,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: mint,
            title: const Text(
              'I have read and understood this note.',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF351A22),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFFF647C)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFFF9EAA)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFFFDCE1), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
