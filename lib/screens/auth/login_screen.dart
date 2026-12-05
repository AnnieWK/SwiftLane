import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../widgets/primary_button.dart';
import '../home/courier_home_screen.dart';
import '../home/home_screen.dart';
import '../business/business_dashboard_screen.dart';
import 'signup_screen.dart';

enum LoginPortal { customer, staff, business }

class LoginScreen extends StatefulWidget {
  final LoginPortal portal;
  const LoginScreen({super.key, this.portal = LoginPortal.customer});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  bool get _isStaffPortal => widget.portal == LoginPortal.staff;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final appState = context.read<AppState>();
    final user = await appState.authenticatePersistent(
      email: _emailController.text,
      password: _passwordController.text,
      staffPortal: _isStaffPortal,
      businessPortal: widget.portal == LoginPortal.business,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.portal == LoginPortal.business
                ? 'Invalid business credentials or wrong portal.'
                : _isStaffPortal
                ? 'Invalid rider/staff credentials or wrong portal.'
                : 'Invalid customer credentials or wrong portal.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => user.usesStaffPortal
            ? const CourierHomeScreen()
            : user.isBusiness
                ? const BusinessDashboardScreen()
                : const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.portal == LoginPortal.business
            ? 'Business login'
            : _isStaffPortal
                ? 'Staff & rider login'
                : 'Customer login'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 32),
                Text(
                  widget.portal == LoginPortal.business
                      ? 'Business operations'
                      : _isStaffPortal
                          ? 'Delivery operations'
                          : 'Welcome back',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.portal == LoginPortal.business
                      ? 'Sign in to manage business deliveries and analytics.'
                      : _isStaffPortal
                      ? 'Sign in to manage or complete deliveries.'
                      : 'Log in to book and track a delivery.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                _DemoModeNotice(staffPortal: _isStaffPortal),
                const SizedBox(height: 28),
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
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Log in',
                  loading: _loading,
                  onPressed: _login,
                ),
                const SizedBox(height: 16),
                if (widget.portal != LoginPortal.business) TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SignupScreen(
                        accountType: _isStaffPortal
                            ? AccountType.rider
                            : AccountType.customer,
                      ),
                    ),
                  ),
                  child: Text(
                    _isStaffPortal
                        ? 'Apply to become a SwiftLane rider'
                        : 'Create a customer account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoModeNotice extends StatelessWidget {
  final bool staffPortal;
  const _DemoModeNotice({required this.staffPortal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        staffPortal
            ? 'Demo rider: rider@swiftlane.demo / rider123\n'
                'Demo staff: staff@swiftlane.demo / staff123'
            : 'Demo customer: customer@swiftlane.demo / customer123\n'
                'Demo business: business@swiftlane.demo / business123',
        style: const TextStyle(color: AppColors.navy, fontSize: 12),
      ),
    );
  }
}
