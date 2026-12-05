import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/constants/app_colors.dart';
import '../../models/business_registration.dart';
import '../../widgets/primary_button.dart';
import 'business_dashboard_screen.dart';

class BusinessRegistrationScreen extends StatefulWidget {
  const BusinessRegistrationScreen({super.key});

  @override
  State<BusinessRegistrationScreen> createState() =>
      _BusinessRegistrationScreenState();
}

class _BusinessRegistrationScreenState
    extends State<BusinessRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    for (final key in [
      'name', 'type', 'registration', 'tax', 'owner', 'contact', 'phone',
      'email', 'address', 'description', 'hours', 'website', 'social',
      'password', 'confirm',
    ]) key: TextEditingController(),
  };
  Uint8List? _logo;
  final _businessDocuments = <Uint8List>[];
  final _verificationDocuments = <Uint8List>[];
  double? _latitude;
  double? _longitude;
  bool _termsAccepted = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1400,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _logo = bytes);
  }

  Future<void> _pickDocuments(List<Uint8List> destination) async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 82);
    final bytes = await Future.wait(files.map((file) => file.readAsBytes()));
    if (mounted) setState(() => destination.addAll(bytes));
  }

  Future<void> _useCurrentLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission is required.')),
        );
      }
      return;
    }
    final position = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fields['password']!.text != _fields['confirm']!.text) {
      _message('Passwords do not match.');
      return;
    }
    if (_logo == null ||
        _businessDocuments.isEmpty ||
        _verificationDocuments.isEmpty) {
      _message('Add a logo, business document, and verification document.');
      return;
    }
    if (_latitude == null || _longitude == null) {
      _message('Add the business GPS location.');
      return;
    }
    if (!_termsAccepted) {
      _message('Accept the Terms & Conditions to continue.');
      return;
    }
    setState(() => _loading = true);
    final registration = BusinessRegistration(
      businessName: _value('name'),
      businessType: _value('type'),
      registrationNumber: _value('registration'),
      taxNumber: _value('tax'),
      ownerName: _value('owner'),
      contactPerson: _value('contact'),
      phone: _value('phone'),
      email: _value('email'),
      address: _value('address'),
      latitude: _latitude!,
      longitude: _longitude!,
      description: _value('description'),
      operatingHours: _value('hours'),
      website: _optional('website'),
      socialMedia: _optional('social'),
      password: _value('password'),
      logo: _logo!,
      businessDocuments: _businessDocuments,
      verificationDocuments: _verificationDocuments,
    );
    final user = await context.read<AppState>().registerBusiness(registration);
    if (!mounted) return;
    setState(() => _loading = false);
    if (user == null) {
      _message(context.read<AppState>().backendError ??
          'Business registration could not be completed.');
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const BusinessDashboardScreen()),
      (_) => false,
    );
  }

  String _value(String key) => _fields[key]!.text.trim();
  String? _optional(String key) =>
      _value(key).isEmpty ? null : _value(key);
  void _message(String value) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  Widget _field(String key, String label, {bool optional = false,
      TextInputType? keyboard, int lines = 1, bool password = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: _fields[key],
        keyboardType: keyboard,
        maxLines: lines,
        obscureText: password,
        decoration: InputDecoration(
          labelText: optional ? '$label (optional)' : label,
        ),
        validator: optional
            ? null
            : (value) => value == null || value.trim().isEmpty
                ? '$label is required'
                : password && value.length < 8
                    ? 'Use at least 8 characters'
                    : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register a business')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const _IntroCard(),
              const SizedBox(height: 22),
              Text('Business identity',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Center(
                child: InkWell(
                  onTap: _pickLogo,
                  borderRadius: BorderRadius.circular(50),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.greyLight,
                    backgroundImage: _logo == null ? null : MemoryImage(_logo!),
                    child: _logo == null
                        ? const Icon(Icons.add_a_photo_outlined,
                            color: AppColors.navy)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _field('name', 'Business name'),
              _field('type', 'Business type / category'),
              _field('registration', 'Business registration number'),
              _field('tax', 'Tax number'),
              _field('owner', 'Owner name'),
              _field('contact', 'Contact person'),
              _field('phone', 'Business phone', keyboard: TextInputType.phone),
              _field('email', 'Business email', keyboard: TextInputType.emailAddress),
              _field('address', 'Business address', lines: 2),
              OutlinedButton.icon(
                onPressed: _useCurrentLocation,
                icon: const Icon(Icons.my_location_rounded),
                label: Text(_latitude == null
                    ? 'Use current GPS location'
                    : '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}'),
              ),
              const SizedBox(height: 14),
              _field('description', 'Business description', lines: 3),
              _field('hours', 'Operating hours'),
              _field('website', 'Website', optional: true,
                  keyboard: TextInputType.url),
              _field('social', 'Social media', optional: true),
              const SizedBox(height: 8),
              _DocumentTile(
                title: 'Business documents',
                count: _businessDocuments.length,
                onTap: () => _pickDocuments(_businessDocuments),
              ),
              const SizedBox(height: 10),
              _DocumentTile(
                title: 'Verification documents',
                count: _verificationDocuments.length,
                onTap: () => _pickDocuments(_verificationDocuments),
              ),
              const SizedBox(height: 22),
              Text('Secure login', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _field('password', 'Password', password: true),
              _field('confirm', 'Confirm password', password: true),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _termsAccepted,
                onChanged: (value) =>
                    setState(() => _termsAccepted = value ?? false),
                title: const Text('I accept the Terms & Conditions'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Submit for admin approval',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Create a verified business account for orders, invoices, revenue and delivery analytics. New accounts remain pending until reviewed.',
          style: TextStyle(color: AppColors.white, height: 1.4),
        ),
      );
}

class _DocumentTile extends StatelessWidget {
  final String title;
  final int count;
  final VoidCallback onTap;
  const _DocumentTile({required this.title, required this.count, required this.onTap});
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        tileColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.greyLight),
        ),
        leading: const Icon(Icons.upload_file_rounded),
        title: Text(title),
        subtitle: Text(count == 0 ? 'Tap to upload' : '$count file(s) selected'),
        trailing: const Icon(Icons.add_rounded),
      );
}
