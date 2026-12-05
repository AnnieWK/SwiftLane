import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../business/business_registration_screen.dart';
import 'login_screen.dart';

class AuthPortalScreen extends StatelessWidget {
  const AuthPortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your portal')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome to SwiftLane',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Customers and delivery staff use separate secure entrances.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              _PortalCard(
                icon: Icons.inventory_2_outlined,
                title: 'Customer login',
                description: 'Book, pay for, and track parcel deliveries.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(
                      portal: LoginPortal.customer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _PortalCard(
                icon: Icons.apartment_rounded,
                title: 'Business portal',
                description: 'Register a business or access orders and analytics.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const _BusinessAccessScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _PortalCard(
                icon: Icons.badge_outlined,
                title: 'Staff & rider login',
                description:
                    'Access courier assignments or apply to become a rider.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(
                      portal: LoginPortal.staff,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BusinessAccessScreen extends StatelessWidget {
  const _BusinessAccessScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Business access')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _PortalCard(
                icon: Icons.login_rounded,
                title: 'Business login',
                description: 'Open your business dashboard.',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const LoginScreen(portal: LoginPortal.business),
                )),
              ),
              const SizedBox(height: 16),
              _PortalCard(
                icon: Icons.app_registration_rounded,
                title: 'Register a business',
                description: 'Submit your company and verification details.',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const BusinessRegistrationScreen(),
                )),
              ),
            ],
          ),
        ),
      );
}

class _PortalCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  const _PortalCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.greyLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.orange),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(description,
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.orange),
          ],
        ),
      ),
    );
  }
}
