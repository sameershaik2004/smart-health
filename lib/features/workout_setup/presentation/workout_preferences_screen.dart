import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/equipment_catalog.dart';
import 'training_goal_safety_screen.dart';
import '../../profile/data/profile_repository.dart';

class WorkoutPreferencesScreen extends StatefulWidget {
  const WorkoutPreferencesScreen({super.key});

  @override
  State<WorkoutPreferencesScreen> createState() =>
      _WorkoutPreferencesScreenState();
}

class _WorkoutPreferencesScreenState extends State<WorkoutPreferencesScreen>
    with WidgetsBindingObserver {
  static const Color _background = Color(0xFF0A0E13);
  static const Color _surface = Color(0xFF131A22);
  static const Color _border = Color(0xFF303944);
  static const Color _mint = Color(0xFF40E6C2);
  static const Color _muted = Color(0xFFA7B0BC);

  final ProfileRepository _profileRepository = ProfileRepository();
  final TextEditingController _customDaysController = TextEditingController();

  String? _trainingLocation;
  int _daysPerWeek = 3;
  bool _isCustomDays = false;
  bool _isSaving = false;
  bool _isLoadingSetup = true;
  bool _showCatalogue = false;
  bool _setupFinalized = false;
  bool _isLeaving = false;
  String? _daysError;
  String? _saveError;
  Timer? _draftSaveTimer;
  Future<void> _draftSaveQueue = Future<void>.value();

  final Set<String> _selectedEquipment = <String>{};
  List<EquipmentGroup> get _equipmentGroups =>
      _trainingLocation == 'gym' ? gymEquipmentGroups : homeEquipmentGroups;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadSavedSetup());
  }

  @override
  void dispose() {
    _draftSaveTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _customDaysController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_flushDraftSave());
    }
  }

  Future<void> _loadSavedSetup() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoadingSetup = false);
      return;
    }

    try {
      final draft = await _profileRepository.getWorkoutSetupDraft(user.uid);
      final saved = draft ?? await _profileRepository.getWorkoutSetup(user.uid);
      if (saved == null || !mounted) return;

      final rawEquipment = saved['equipmentIds'] ?? saved['equipment'];
      final equipmentIds = rawEquipment is List
          ? rawEquipment.whereType<String>()
          : const <String>[];
      final days = saved['daysPerWeek'];
      final trainingLocation = saved['trainingLocation'];
      final isCustomDays = saved['isCustomDays'] == true;

      setState(() {
        _trainingLocation = trainingLocation is String
            ? trainingLocation
            : null;
        _daysPerWeek = days is num && days >= 1 && days <= 7 ? days.toInt() : 3;
        _isCustomDays = isCustomDays;
        _customDaysController.text = isCustomDays ? '$_daysPerWeek' : '';
        _selectedEquipment
          ..clear()
          ..addAll(equipmentIds);
        _showCatalogue = saved['showCatalogue'] == true;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not load workout setup progress: $error\n$stackTrace');
    } finally {
      if (mounted) setState(() => _isLoadingSetup = false);
    }
  }

  void _scheduleDraftSave() {
    if (_isLoadingSetup) return;
    _draftSaveTimer?.cancel();
    _draftSaveTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(_writeDraftSnapshot());
    });
  }

  Future<void> _writeDraftSnapshot() {
    if (_isLoadingSetup || _setupFinalized) return Future<void>.value();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Future<void>.value();

    final daysPerWeek = _daysPerWeek;
    final trainingLocation = _trainingLocation;
    final equipmentIds = _selectedEquipment.toList();
    final isCustomDays = _isCustomDays;
    final showCatalogue = _showCatalogue;

    _draftSaveQueue = _draftSaveQueue
        .then(
          (_) => _profileRepository.saveWorkoutSetupDraft(
            uid: user.uid,
            daysPerWeek: daysPerWeek,
            trainingLocation: trainingLocation,
            equipmentIds: equipmentIds,
            isCustomDays: isCustomDays,
            showCatalogue: showCatalogue,
          ),
        )
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('Workout setup draft save failed: $error\n$stackTrace');
          if (mounted) {
            setState(() {
              _saveError = 'Your progress could not sync. Check your connection and try again.';
            });
          }
        });
    return _draftSaveQueue;
  }

  Future<void> _flushDraftSave() async {
    _draftSaveTimer?.cancel();
    await _writeDraftSnapshot();
  }

  Future<void> _leaveSetup() async {
    if (_isLeaving || _isSaving) return;
    _isLeaving = true;
    await _flushDraftSave();
    if (mounted) Navigator.of(context).pop(false);
  }

  void _chooseLocation(String location) {
    setState(() {
      _trainingLocation = location;
      _selectedEquipment.clear();
      _daysError = null;
      _saveError = null;
    });
    _scheduleDraftSave();
  }

  void _chooseCommonDays(int days) {
    setState(() {
      _daysPerWeek = days;
      _isCustomDays = false;
      _daysError = null;
    });
    _scheduleDraftSave();
  }

  void _chooseCustomDays() {
    setState(() {
      _isCustomDays = true;
      _daysError = null;
    });
    _scheduleDraftSave();
  }

  void _updateCustomDays(String value) {
    final days = int.tryParse(value);

    setState(() {
      if (days == null || days < 1 || days > 7) {
        _daysError = 'Enter a number from 1 to 7.';
      } else {
        _daysPerWeek = days;
        _daysError = null;
      }
    });
    if (days != null && days >= 1 && days <= 7) {
      _scheduleDraftSave();
    }
  }

  void _toggleEquipment(String id) {
    setState(() {
      _saveError = null;

      if (id == 'no_equipment') {
        _selectedEquipment
          ..clear()
          ..add(id);
        return;
      }

      _selectedEquipment.remove('no_equipment');

      if (_selectedEquipment.contains(id)) {
        _selectedEquipment.remove(id);
      } else {
        _selectedEquipment.add(id);
      }
    });
    _scheduleDraftSave();
  }

  void _continueToCatalogue() {
    if (_trainingLocation == null) {
      _showMessage('Choose Gym or Home workout to continue.');
      return;
    }

    if (_isCustomDays) {
      final days = int.tryParse(_customDaysController.text);

      if (days == null || days < 1 || days > 7) {
        setState(() => _daysError = 'Enter a number from 1 to 7.');
        return;
      }

      setState(() {
        _daysPerWeek = days;
        _showCatalogue = true;
      });
      _scheduleDraftSave();
      return;
    }

    setState(() => _showCatalogue = true);
    setState(() {
      _saveError = null;
    });
    _scheduleDraftSave();
  }

  Future<void> _saveEquipmentChoices() async {
    if (_selectedEquipment.isEmpty) {
      setState(() {
        _saveError = _trainingLocation == 'home'
            ? 'Choose your equipment or select “No equipment”.'
            : 'Choose the equipment available at your gym.';
      });
      return;
    }

    if (_isSaving) return;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      _draftSaveTimer?.cancel();
      await _draftSaveQueue;
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw StateError('You are signed out. Please sign in again.');
      }

      await _profileRepository.saveWorkoutSetup(
        uid: user.uid,
        daysPerWeek: _daysPerWeek,
        trainingLocation: _trainingLocation!,
        equipmentIds: _selectedEquipment.toList(),
      );

      if (!mounted) return;
      _setupFinalized = true;
      Navigator.of(context).pushReplacement<bool, bool>(
        MaterialPageRoute<bool>(
          builder: (_) => const TrainingGoalSafetyScreen(),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Workout setup save failed: $error\n$stackTrace');
      if (!mounted) return;
      final message = error is FirebaseException
          ? switch (error.code) {
              'permission-denied' => 'Firebase rules blocked this save. Check that signed-in users can write only to their own profile.',
              'unavailable' || 'deadline-exceeded' => 'Could not reach Firebase. Check your connection and try again.',
              'unauthenticated' => 'Please sign in again, then retry saving.',
              _ =>
                'Firebase could not save your setup (${error.code}). Try again.',
            }
          : 'Could not save these choices. Please try again.';
      setState(() {
        _saveError = message;
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF252D37),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool showCatalogue = _showCatalogue;

    return PopScope<void>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && !_setupFinalized) {
          if (!_isLeaving) unawaited(_flushDraftSave());
        }
      },
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            tooltip: showCatalogue ? 'Back to training setup' : 'Back',
            onPressed: _isSaving
                ? null
                : showCatalogue
                ? () {
                    setState(() {
                      _showCatalogue = false;
                    });
                    _scheduleDraftSave();
                  }
                : _leaveSetup,
            icon: Icon(
              showCatalogue ? Icons.arrow_back_rounded : Icons.close_rounded,
            ),
          ),
          title: Text(showCatalogue ? 'Equipment catalogue' : 'Training setup'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: showCatalogue ? 1 : 0.5,
              minHeight: 3,
              backgroundColor: _surface,
              valueColor: const AlwaysStoppedAnimation<Color>(_mint),
            ),
          ),
        ),
        body: SafeArea(
          child: _isLoadingSetup
              ? const Center(child: CircularProgressIndicator(color: _mint))
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: showCatalogue
                      ? _buildCataloguePage()
                      : _buildSetupPage(),
                ),
        ),
      ),
    );
  }

  Widget _buildSetupPage() {
    return Column(
      key: const ValueKey('setup-page'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
            children: [
              const Text(
                'How do you want to train?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Choose the setup that works for you.',
                style: TextStyle(color: _muted, fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: _LocationCard(
                      title: 'Gym',
                      subtitle: 'Train with gym equipment',
                      icon: Icons.fitness_center_rounded,
                      selected: _trainingLocation == 'gym',
                      onTap: () => _chooseLocation('gym'),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: _LocationCard(
                      title: 'Home',
                      subtitle: 'Train in your own space',
                      icon: Icons.home_rounded,
                      selected: _trainingLocation == 'home',
                      onTap: () => _chooseLocation('home'),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: _trainingLocation == null
                    ? const SizedBox(width: double.infinity)
                    : _buildDaysSection(),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 14),
                _InlineError(message: _saveError!),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: _trainingLocation == null
                  ? null
                  : _continueToCatalogue,
              style: FilledButton.styleFrom(
                backgroundColor: _mint,
                foregroundColor: _background,
                disabledBackgroundColor: _surface,
                disabledForegroundColor: _muted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(width: 9),
                  Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDaysSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How many days can you train?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Pick a routine that feels realistic for you.',
            style: TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children:
                [1, 3, 5].map((days) {
                  return _DayChoice(
                    label: '$days ${days == 1 ? 'day' : 'days'}',
                    selected: !_isCustomDays && _daysPerWeek == days,
                    onTap: () => _chooseCommonDays(days),
                  );
                }).toList()..add(
                  _DayChoice(
                    label: 'Custom',
                    selected: _isCustomDays,
                    onTap: _chooseCustomDays,
                  ),
                ),
          ),
          if (_isCustomDays) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _customDaysController,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(1),
              ],
              onChanged: _updateCustomDays,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                labelText: 'Days per week',
                hintText: 'Enter 1 to 7',
                errorText: _daysError,
                filled: true,
                fillColor: _surface,
                labelStyle: const TextStyle(color: _muted),
                hintStyle: const TextStyle(color: _muted),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: _mint, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFFFF647C)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFFFF647C),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCataloguePage() {
    final title = _trainingLocation == 'gym'
        ? 'What equipment is at your gym?'
        : 'What equipment do you have at home?';

    return Column(
      key: const ValueKey('catalogue-page'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Open a muscle group and select the equipment you can use.',
                style: TextStyle(color: _muted, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 5),
              const Text(
                'Your progress saves as you go. You can leave and continue later.',
                style: TextStyle(color: _mint, fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                '${_daysPerWeek == 1 ? '1 day' : '$_daysPerWeek days'} per week · '
                '${_trainingLocation == 'gym' ? 'Gym' : 'Home workout'}',
                style: const TextStyle(
                  color: _mint,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              ..._equipmentGroups.map(
                (group) => _EquipmentGroupTile(
                  group: group,
                  selectedEquipment: _selectedEquipment,
                  onToggle: _toggleEquipment,
                ),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 8),
                _InlineError(message: _saveError!),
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
              onPressed: _isSaving ? null : _saveEquipmentChoices,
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
                  : Text(
                      'Save ${_selectedEquipment.length} choices',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  static const Color _surface = Color(0xFF131A22);
  static const Color _border = Color(0xFF303944);
  static const Color _mint = Color(0xFF40E6C2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 148,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF142923) : _surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? _mint : _border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  icon,
                  color: selected ? _mint : Colors.white70,
                  size: 31,
                ),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                style: const TextStyle(
                  color: Color(0xFFA7B0BC),
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChoice extends StatelessWidget {
  const _DayChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const Color _surface = Color(0xFF131A22);
  static const Color _border = Color(0xFF303944);
  static const Color _mint = Color(0xFF40E6C2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? _mint.withValues(alpha: 0.14) : _surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? _mint : _border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _mint : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EquipmentGroupTile extends StatelessWidget {
  const _EquipmentGroupTile({
    required this.group,
    required this.selectedEquipment,
    required this.onToggle,
  });

  final EquipmentGroup group;
  final Set<String> selectedEquipment;
  final ValueChanged<String> onToggle;

  static const Color _surface = Color(0xFF131A22);
  static const Color _border = Color(0xFF303944);
  static const Color _mint = Color(0xFF40E6C2);

  @override
  Widget build(BuildContext context) {
    final selectedCount = group.items
        .where((item) => selectedEquipment.contains(item.id))
        .length;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          iconColor: _mint,
          collapsedIconColor: Colors.white70,
          title: Text(
            group.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selectedCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _mint.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$selectedCount selected',
                    style: const TextStyle(
                      color: _mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: group.items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                childAspectRatio: 0.98,
              ),
              itemBuilder: (context, index) {
                final item = group.items[index];
                final selected = selectedEquipment.contains(item.id);

                return _EquipmentCard(
                  item: item,
                  selected: selected,
                  onTap: () => onToggle(item.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  const _EquipmentCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final EquipmentItem item;
  final bool selected;
  final VoidCallback onTap;

  static const Color _surface = Color(0xFF0D131A);
  static const Color _border = Color(0xFF303944);
  static const Color _mint = Color(0xFF40E6C2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF142923) : _surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: selected ? _mint : _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: ColoredBox(
                    // A consistent light image tile makes the few illustrations
                    // with white backgrounds blend in instead of forming boxes.
                    color: const Color(0xFFFEFEFE),
                    child: SizedBox.expand(
                      child: item.imagePath == null
                          ? Icon(
                              item.icon,
                              size: 42,
                              color: const Color(0xFF26323A),
                            )
                          : Image.asset(
                              item.imagePath!,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    item.icon,
                                    size: 42,
                                    color: const Color(0xFF26323A),
                                  ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                selected ? 'Selected' : 'Tap to select',
                style: TextStyle(
                  color: selected ? _mint : const Color(0xFFA7B0BC),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF351A22),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFFF647C)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFFF9EAA),
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFFFDCE1),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
