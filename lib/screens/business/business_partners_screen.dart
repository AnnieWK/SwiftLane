import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class BusinessPartnersScreen extends StatelessWidget {
  const BusinessPartnersScreen({super.key});

  static const _partners = [
    ('Melcom', 'Retail and household deliveries', Icons.storefront_outlined),
    ('HealthPlus Pharmacy', 'Prescription and wellness parcels', Icons.local_pharmacy_outlined),
    ('Accra Fresh Market', 'Same-day grocery deliveries', Icons.shopping_basket_outlined),
    ('Kumasi SME Hub', 'Scheduled deliveries for local businesses', Icons.business_center_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business partners')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.apartment_rounded, color: AppColors.orange, size: 34),
                  SizedBox(height: 12),
                  Text('Deliver with SwiftLane for Business',
                      style: TextStyle(color: AppColors.white, fontSize: 21,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text(
                    'Reliable scheduled, same-day, and bulk delivery for shops, pharmacies, restaurants, and growing teams.',
                    style: TextStyle(color: AppColors.greyLight, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Businesses we deliver for',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ..._partners.map((partner) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.orange.withValues(alpha: .15),
                      child: Icon(partner.$3, color: AppColors.orangeDark),
                    ),
                    title: Text(partner.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(partner.$2),
                    trailing: const Icon(Icons.verified_rounded,
                        color: AppColors.orangeDark),
                  ),
                )),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Business onboarding request started.')),
              ),
              icon: const Icon(Icons.handshake_outlined),
              label: const Text('Register your business'),
            ),
          ],
        ),
      ),
    );
  }
}
