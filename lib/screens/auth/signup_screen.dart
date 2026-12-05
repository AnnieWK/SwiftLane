import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_state.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../widgets/primary_button.dart';
import '../home/courier_home_screen.dart';
import '../home/home_screen.dart';

class SignupScreen extends StatefulWidget {
  final AccountType accountType;
  const SignupScreen({
    super.key,
    this.accountType = AccountType.customer,
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _schoolNameController = TextEditingController();
  final _studentProofController = TextEditingController();

  DateTime? _dateOfBirth;
  bool? _hasLicense;
  DateTime? _licenseExpiry;
  bool? _isStudent;
  bool _loading = false;

  bool get _isRider => widget.accountType == AccountType.rider;

  int? get _age {
    final birthDate = _dateOfBirth;
    if (birthDate == null) return null;
    final today = DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  bool get _educationAgeEligible => _age != null && _age! >= 18 && _age! <= 25;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _licenseNumberController.dispose();
    _schoolNameController.dispose();
    _studentProofController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 18, now.month, now.day),
    );
    if (selected == null) return;
    setState(() {
      _dateOfBirth = selected;
      if (!_educationAgeEligible) {
        _isStudent = false;
        _schoolNameController.clear();
        _studentProofController.clear();
      }
    });
  }

  Future<void> _pickLicenseExpiry() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year + 1, now.month, now.day),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year + 10, now.month, now.day),
    );
    if (selected != null) setState(() => _licenseExpiry = selected);
  }

  String? _riderValidationError() {
    if (!_isRider) return null;
    if (_dateOfBirth == null) return 'Select your date of birth.';
    if ((_age ?? 0) < 18) return 'Riders must be at least 18 years old.';
    if (_hasLicense == null) return 'Select your rider license status.';
    if (_hasLicense == true) {
      if (_licenseNumberController.text.trim().isEmpty) {
        return 'Enter your rider license number.';
      }
      if (_licenseExpiry == null || !_licenseExpiry!.isAfter(DateTime.now())) {
        return 'Provide a rider license that has not expired.';
      }
    }
    if (_educationAgeEligible && _isStudent == null) {
      return 'Tell us whether you are currently a student.';
    }
    if (_educationAgeEligible &&
        _isStudent == true &&
        _schoolNameController.text.trim().isEmpty) {
      return 'Enter the name of your school or university.';
    }
    if (_educationAgeEligible &&
        _isStudent == true &&
        _studentProofController.text.trim().isEmpty) {
      return 'Enter a student ID or verification reference.';
    }
    return null;
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    final riderError = _riderValidationError();
    if (riderError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(riderError)));
      return;
    }

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final proof = _studentProofController.text.trim();
    final user = SwiftLaneUser(
      uid: const Uuid().v4(),
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      accountType: widget.accountType,
      dateOfBirth: _dateOfBirth,
      hasLicense: _hasLicense ?? false,
      licenseNumber:
          _hasLicense == true ? _licenseNumberController.text.trim() : null,
      licenseExpiry: _hasLicense == true ? _licenseExpiry : null,
      isStudent: _educationAgeEligible && _isStudent == true,
      schoolName: _schoolNameController.text.trim().isEmpty
          ? null
          : _schoolNameController.text.trim(),
      studentProofReference: proof.isEmpty ? null : proof,
      studentVerified:
          _educationAgeEligible && _isStudent == true && proof.isNotEmpty,
    );
    final registered = await context
        .read<AppState>()
        .registerUserPersistent(user, _passwordController.text);
    if (!mounted) return;
    if (registered == null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An account already uses this email.')),
      );
      return;
    }
    setState(() => _loading = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            registered.isRider ? const CourierHomeScreen() : const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRider ? 'Rider application' : 'Customer signup'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (_isRider) ...[
                Text('Identity and eligibility',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text(
                  'Riders must be at least 18. License and student details are '
                  'checked before assignments are activated.',
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
                const SizedBox(height: 18),
              ],
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (value) => value == null || value.trim().length < 9
                    ? 'Enter a valid number'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value == null || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) => value == null || value.length < 6
                    ? 'At least 6 characters'
                    : null,
              ),
              if (_isRider) ...[
                const SizedBox(height: 24),
                _DateSelectionTile(
                  label: 'Date of birth',
                  value: _dateOfBirth == null
                      ? 'Required · minimum age 18'
                      : '${DateFormat.yMMMd().format(_dateOfBirth!)} '
                          '(age $_age)',
                  onTap: _pickBirthDate,
                ),
                const SizedBox(height: 20),
                Text('Do you have a valid rider license?',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Yes',
                        selected: _hasLicense == true,
                        onTap: () => setState(() => _hasLicense = true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'No / expired',
                        selected: _hasLicense == false,
                        onTap: () => setState(() {
                          _hasLicense = false;
                          _licenseExpiry = null;
                          _licenseNumberController.clear();
                        }),
                      ),
                    ),
                  ],
                ),
                if (_hasLicense == true) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _licenseNumberController,
                    decoration:
                        const InputDecoration(labelText: 'License number'),
                  ),
                  const SizedBox(height: 12),
                  _DateSelectionTile(
                    label: 'License expiry date',
                    value: _licenseExpiry == null
                        ? 'Select expiry date'
                        : DateFormat.yMMMd().format(_licenseExpiry!),
                    onTap: _pickLicenseExpiry,
                  ),
                ],
                if (_hasLicense == false) ...[
                  const SizedBox(height: 12),
                  const _InformationBox(
                    icon: Icons.pedal_bike_rounded,
                    text: 'You can still work with SwiftLane. You will receive '
                        'a company bicycle and bicycle-only assignments.',
                  ),
                ],
                if (_educationAgeEligible) ...[
                  const SizedBox(height: 24),
                  Text('Education benefit',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text(
                    'Verified students aged 18–25 keep 90% of earnings. '
                    'Other riders keep 70%.',
                    style: TextStyle(color: AppColors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ChoiceButton(
                          label: 'I am a student',
                          selected: _isStudent == true,
                          onTap: () => setState(() => _isStudent = true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ChoiceButton(
                          label: 'Not a student',
                          selected: _isStudent == false,
                          onTap: () => setState(() {
                            _isStudent = false;
                            _schoolNameController.clear();
                            _studentProofController.clear();
                          }),
                        ),
                      ),
                    ],
                  ),
                  if (_isStudent == true) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _schoolNameController,
                      decoration: const InputDecoration(
                        labelText: 'School or university name',
                        helperText: 'Required for education-benefit review',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _studentProofController,
                      decoration: const InputDecoration(
                        labelText: 'Student ID / verification reference',
                        helperText: 'Required for the 90% education benefit',
                      ),
                    ),
                  ],
                ],
              ],
              const SizedBox(height: 28),
              PrimaryButton(
                label: _isRider ? 'Submit rider application' : 'Create account',
                loading: _loading,
                onPressed: _signup,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateSelectionTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _DateSelectionTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_month_outlined),
        ),
        child: Text(value),
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.orange : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.orange : AppColors.greyLight,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? AppColors.navy : AppColors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _InformationBox extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InformationBox({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.orangeDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.navy, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
