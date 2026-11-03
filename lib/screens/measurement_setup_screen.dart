import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MeasurementSetupScreen extends StatefulWidget {
  const MeasurementSetupScreen({
    super.key,
    this.onComplete,
    this.initialGuide,
    this.initialMeasurements,
  });

  final Future<void> Function(Map<String, String> measurements)? onComplete;
  final String? initialGuide;
  final Map<String, String>? initialMeasurements;

  @override
  State<MeasurementSetupScreen> createState() => _MeasurementSetupScreenState();
}

class _MeasurementSetupScreenState extends State<MeasurementSetupScreen> {
  static const Color _background = Color(0xFF0A0E13);
  static const Color _surface = Color(0xFF131A22);
  static const Color _surfaceLight = Color(0xFF1A222C);
  static const Color _border = Color(0xFF303A46);
  static const Color _mint = Color(0xFF40E6C2);
  static const Color _text = Color(0xFFF5F7FA);
  static const Color _muted = Color(0xFFA7B0BC);

  static const List<String> _stageNames = [
    'Upper',
    'Core',
    'Arms',
    'Legs',
    'Stats',
  ];

  static const List<_MeasurementStep> _steps = [
    _MeasurementStep(
      id: 'neck',
      title: 'Neck',
      unit: 'cm',
      stage: 0,
      instruction:
          'Keep the tape level around the base of your neck. '
          'Keep it snug, but do not pull it tight.',
    ),
    _MeasurementStep(
      id: 'chest',
      title: 'Chest',
      unit: 'cm',
      stage: 0,
      instruction:
          'Keep the tape level around your chest, under your arms. '
          'Stand naturally and breathe normally.',
    ),
    _MeasurementStep(
      id: 'waist',
      title: 'Waist',
      unit: 'cm',
      stage: 1,
      instruction:
          'Measure around your natural waist. Keep the tape level '
          'and breathe normally.',
    ),
    _MeasurementStep(
      id: 'hips',
      title: 'Hips',
      unit: 'cm',
      stage: 1,
      instruction:
          'Keep the tape level around the widest part of your hips '
          'and glutes.',
    ),
    _MeasurementStep(
      id: 'upper_arm',
      title: 'Upper arm',
      unit: 'cm',
      stage: 2,
      paired: true,
      instruction:
          'Measure around the middle of your relaxed upper arm, '
          'between your shoulder and elbow.',
    ),
    _MeasurementStep(
      id: 'forearm',
      title: 'Forearm',
      unit: 'cm',
      stage: 2,
      paired: true,
      instruction:
          'Measure around the fullest part of your forearm, '
          'between your elbow and wrist.',
    ),
    _MeasurementStep(
      id: 'wrist',
      title: 'Wrist',
      unit: 'cm',
      stage: 2,
      paired: true,
      optional: true,
      instruction:
          'Measure just above your wrist bones. Wrist tracking is '
          'optional; leave both sides blank to skip it.',
    ),
    _MeasurementStep(
      id: 'thigh',
      title: 'Thigh',
      unit: 'cm',
      stage: 3,
      paired: true,
      instruction:
          'Measure around the middle of each thigh, halfway between '
          'your hip crease and kneecap.',
    ),
    _MeasurementStep(
      id: 'calf',
      title: 'Calf',
      unit: 'cm',
      stage: 3,
      paired: true,
      instruction: 'Measure around the widest part of each calf.',
    ),
    _MeasurementStep(
      id: 'height',
      title: 'Height',
      unit: 'cm',
      stage: 4,
      instruction:
          'Stand barefoot against a wall, look straight ahead, '
          'and measure from the floor to the top of your head.',
    ),
    _MeasurementStep(
      id: 'weight',
      title: 'Weight',
      unit: 'kg',
      stage: 4,
      instruction:
          'Use a level scale and stand still in the center. '
          'For consistent progress tracking, weigh under similar conditions.',
    ),
  ];

  late final Map<String, TextEditingController> _controllers;

  String? _selectedGuide;
  int _currentIndex = 0;
  bool _choosingGuide = true;
  bool _showInstructions = false;

  _MeasurementStep get _currentStep => _steps[_currentIndex];

  @override
  void initState() {
    super.initState();

    final guide = widget.initialGuide?.toLowerCase();
    if (guide == 'male' || guide == 'female') {
      _selectedGuide = guide;
      _choosingGuide = false;
    }

    _controllers = {};

    for (final step in _steps) {
      if (step.paired) {
        _controllers[_controllerKey(step.id, 'left')] = TextEditingController(
          text: widget.initialMeasurements?['${step.id}_left'] ?? '',
        );
        _controllers[_controllerKey(step.id, 'right')] = TextEditingController(
          text: widget.initialMeasurements?['${step.id}_right'] ?? '',
        );
      } else {
        _controllers[_controllerKey(step.id, 'value')] = TextEditingController(
          text: widget.initialMeasurements?[step.id] ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _controllerKey(String id, String side) => '${id}_$side';

  String _assetPath(String measurementId, String guide) {
    return 'assets/images/measurement_${measurementId}_$guide.png';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: _surfaceLight),
      );
  }

  void _continue() {
    FocusScope.of(context).unfocus();

    if (_choosingGuide) {
      if (_selectedGuide == null) {
        _showMessage('Choose a measurement guide to continue.');
        return;
      }

      setState(() {
        _choosingGuide = false;
        _showInstructions = false;
      });
      return;
    }

    if (!_isCurrentMeasurementValid()) {
      _showMessage('Enter a valid measurement to continue.');
      return;
    }

    if (_currentIndex < _steps.length - 1) {
      setState(() {
        _currentIndex++;
        _showInstructions = false;
      });
      return;
    }

    _finishSetup();
  }

  bool _isCurrentMeasurementValid() {
    final step = _currentStep;

    if (step.paired) {
      final left = _controllers[_controllerKey(step.id, 'left')]!.text.trim();
      final right = _controllers[_controllerKey(step.id, 'right')]!.text.trim();

      if (step.optional && left.isEmpty && right.isEmpty) {
        return true;
      }

      return _isPositiveNumber(left) && _isPositiveNumber(right);
    }

    final value = _controllers[_controllerKey(step.id, 'value')]!.text.trim();
    return _isPositiveNumber(value);
  }

  bool _isPositiveNumber(String value) {
    final parsed = double.tryParse(value);
    return parsed != null && parsed > 0;
  }

  void _goBack() {
    FocusScope.of(context).unfocus();

    if (_choosingGuide) return;

    if (_currentIndex == 0) {
      if (widget.initialGuide != null) {
        Navigator.of(context).pop();
        return;
      }

      setState(() {
        _choosingGuide = true;
        _showInstructions = false;
      });
      return;
    }

    setState(() {
      _currentIndex--;
      _showInstructions = false;
    });
  }

  Future<void> _finishSetup() async {
    final results = <String, String>{'measurementGuide': _selectedGuide!};

    for (final step in _steps) {
      if (step.paired) {
        results['${step.id}_left'] =
            _controllers[_controllerKey(step.id, 'left')]!.text.trim();
        results['${step.id}_right'] =
            _controllers[_controllerKey(step.id, 'right')]!.text.trim();
      } else {
        results[step.id] = _controllers[_controllerKey(step.id, 'value')]!.text
            .trim();
      }
    }

    try {
      await widget.onComplete?.call(results);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: _surface,
            title: const Text(
              'Measurements saved',
              style: TextStyle(color: _text),
            ),
            content: const Text(
              'Your latest measurements have been saved to your profile.',
              style: TextStyle(color: _muted),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Done', style: TextStyle(color: _mint)),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        _showMessage('Could not save your measurements. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _choosingGuide
                    ? _buildGuideContent()
                    : _buildMeasurementContent(),
              ),
            ),
            if (!_choosingGuide) _buildStageIndicator(),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final activeStage = _choosingGuide ? -1 : _currentStep.stage;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          const Icon(Icons.monitor_heart_rounded, color: _mint, size: 30),
          const SizedBox(width: 8),
          const Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'SMART',
                    style: TextStyle(color: _text),
                  ),
                  TextSpan(
                    text: 'HEALTH',
                    style: TextStyle(color: _mint),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _choosingGuide ? 'YOUR GUIDE' : 'STEP ${activeStage + 1} OF 5',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 112,
                child: Row(
                  children: List.generate(_stageNames.length, (index) {
                    final active = !_choosingGuide && index <= activeStage;

                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(
                          right: index == _stageNames.length - 1 ? 0 : 5,
                        ),
                        decoration: BoxDecoration(
                          color: active ? _mint : _border,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuideContent() {
    return SingleChildScrollView(
      key: const ValueKey('choose-guide'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose your',
            style: TextStyle(
              color: _text,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
          const Text(
            'measurement guide',
            style: TextStyle(
              color: _mint,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'We’ll use your choice to show the matching body-measurement illustrations.',
            style: TextStyle(color: _muted, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _buildGuideCard(guide: 'male', title: 'Male guide'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGuideCard(guide: 'female', title: 'Female guide'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _border),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: _mint, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This selects the guide illustrations only. You can change it later.',
                    style: TextStyle(color: _muted, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard({required String guide, required String title}) {
    final selected = _selectedGuide == guide;

    return GestureDetector(
      onTap: () => setState(() => _selectedGuide = guide),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 300,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? _mint : _border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _mint.withValues(alpha: 0.12),
                    blurRadius: 18,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  _assetPath('waist', guide),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.person_rounded,
                        color: _muted,
                        size: 72,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: _mint,
                      size: 18,
                    ),
                  ),
                Flexible(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selected ? _mint : _text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementContent() {
    final step = _currentStep;
    final guide = _selectedGuide!;

    return SingleChildScrollView(
      key: ValueKey('measurement-${step.id}-$guide'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: 'Measure your ',
                  style: TextStyle(color: _text),
                ),
                TextSpan(
                  text: step.title.toLowerCase(),
                  style: const TextStyle(color: _mint),
                ),
              ],
            ),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            step.id == 'wrist'
                ? 'Optional progress measurement'
                : 'Follow the guide and enter your measurement.',
            style: const TextStyle(color: _muted, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          _buildHeroImage(step, guide),
          const SizedBox(height: 16),
          _buildMeasurementCard(step),
        ],
      ),
    );
  }

  Widget _buildHeroImage(_MeasurementStep step, String guide) {
    return Container(
      height: 270,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF18212A), Color(0xFF0E1319)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _assetPath(step.id, guide),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: _muted,
                      size: 42,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _background.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _mint, width: 1.5),
                ),
                child: Text(
                  step.title.toUpperCase(),
                  style: const TextStyle(
                    color: _mint,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementCard(_MeasurementStep step) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your measurement',
            style: TextStyle(
              color: _text,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          if (step.paired)
            Row(
              children: [
                Expanded(
                  child: _buildInput(step: step, side: 'left', label: 'Left'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInput(step: step, side: 'right', label: 'Right'),
                ),
              ],
            )
          else
            _buildInput(
              step: step,
              side: 'value',
              label: step.id == 'height'
                  ? 'Height'
                  : step.id == 'weight'
                  ? 'Weight'
                  : step.title,
            ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _showInstructions = !_showInstructions);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: _surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: _mint,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: _background,
                      size: 22,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'How to measure',
                      style: TextStyle(
                        color: _text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: _muted, size: 26),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            crossFadeState: _showInstructions
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                step.instruction,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required _MeasurementStep step,
    required String side,
    required String label,
  }) {
    final controller = _controllers[_controllerKey(step.id, side)]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step.paired) ...[
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
        ],
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          style: const TextStyle(
            color: _text,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            hintText: '--',
            hintStyle: const TextStyle(color: _muted),
            suffixText: step.unit,
            suffixStyle: const TextStyle(
              color: _muted,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: _background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _mint, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStageIndicator() {
    final activeStage = _currentStep.stage;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        children: List.generate(_stageNames.length, (index) {
          final active = index == activeStage;
          final complete = index < activeStage;

          return Expanded(
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active || complete ? _mint : _background,
                    border: Border.all(
                      color: active || complete ? _mint : _muted,
                      width: 2,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: _mint.withValues(alpha: 0.35),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _stageNames[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? _mint : _muted,
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Row(
        children: [
          if (!_choosingGuide) ...[
            SizedBox(
              width: 54,
              height: 58,
              child: OutlinedButton(
                onPressed: _goBack,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _text,
                  side: const BorderSide(color: _border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: SizedBox(
              height: 58,
              child: FilledButton(
                onPressed: _continue,
                style: FilledButton.styleFrom(
                  backgroundColor: _mint,
                  foregroundColor: _background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _choosingGuide
                          ? 'Continue'
                          : _currentIndex == _steps.length - 1
                          ? 'Finish setup'
                          : 'Continue',
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.arrow_forward_rounded),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeasurementStep {
  const _MeasurementStep({
    required this.id,
    required this.title,
    required this.unit,
    required this.stage,
    required this.instruction,
    this.paired = false,
    this.optional = false,
  });

  final String id;
  final String title;
  final String unit;
  final int stage;
  final String instruction;
  final bool paired;
  final bool optional;
}
