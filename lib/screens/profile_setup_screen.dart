import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/profile/data/profile_repository.dart';
import 'measurement_setup_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.user});

  final User user;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const _background = Color(0xFF0A0E13);
  static const _surface = Color(0xFF131A22);
  static const _border = Color(0xFF303A46);
  static const _mint = Color(0xFF40E6C2);
  static const _text = Color(0xFFF5F7FA);
  static const _muted = Color(0xFFA7B0BC);

  final _formKey = GlobalKey<FormState>();
  final _profileRepository = ProfileRepository();

  late final TextEditingController _nameController;
  DateTime? _dateOfBirth;
  String? _gender;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.user.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateOfBirth() async {
    final now = DateTime.now();
    final defaultDate = DateTime(now.year - 18, now.month, now.day);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? defaultDate,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _mint,
              onPrimary: _background,
              surface: _surface,
              onSurface: _text,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = selectedDate;
        _errorMessage = null;
      });
    }
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null || _gender == null) {
      setState(() {
        _errorMessage = 'Choose your date of birth and gender to continue.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final name = _nameController.text.trim();

      await widget.user.updateDisplayName(name);

      await _profileRepository.saveBasicProfile(
        uid: widget.user.uid,
        name: name,
        dateOfBirth: _dateOfBirth!,
        gender: _gender!,
        photoUrl: widget.user.photoURL,
      );

      if (!mounted) return;

      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => MeasurementSetupScreen(
            initialGuide: _gender!,
            onComplete: (measurements) {
              return _profileRepository.saveMeasurements(
                uid: widget.user.uid,
                measurements: measurements,
              );
            },
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not save your profile. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        elevation: 0,
        title: const Text('Your profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Let’s make this personal.',
                  style: TextStyle(
                    color: _text,
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your details help us prepare a fitness setup that fits you.',
                  style: TextStyle(color: _muted, fontSize: 15, height: 1.45),
                ),
                const SizedBox(height: 28),
                const _FieldLabel('Name'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(color: _text),
                  decoration: _inputDecoration('Your name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 22),
                const _FieldLabel('Date of birth'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _isSaving ? null : _chooseDateOfBirth,
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: _inputDecoration('Select your date of birth'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _dateOfBirth == null
                                ? 'DD/MM/YYYY'
                                : _formatDate(_dateOfBirth!),
                            style: TextStyle(
                              color: _dateOfBirth == null ? _muted : _text,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(Icons.calendar_month_rounded, color: _mint),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const _FieldLabel('Gender'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _GenderChoice(
                        label: 'Male',
                        icon: Icons.male_rounded,
                        selected: _gender == 'male',
                        onTap: () {
                          setState(() {
                            _gender = 'male';
                            _errorMessage = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _GenderChoice(
                        label: 'Female',
                        icon: Icons.female_rounded,
                        selected: _gender == 'female',
                        onTap: () {
                          setState(() {
                            _gender = 'female';
                            _errorMessage = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFFF9EAA),
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: FilledButton.styleFrom(
                      backgroundColor: _mint,
                      foregroundColor: _background,
                      disabledBackgroundColor: _mint.withValues(alpha: 0.45),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _mint),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFF647C)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFF647C)),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFF5F7FA),
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _GenderChoice extends StatelessWidget {
  const _GenderChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 58,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF18332F) : const Color(0xFF131A22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF40E6C2) : const Color(0xFF303A46),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? const Color(0xFF40E6C2)
                  : const Color(0xFFA7B0BC),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF40E6C2)
                    : const Color(0xFFF5F7FA),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
