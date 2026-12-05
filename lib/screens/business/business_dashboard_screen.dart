import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_drawer.dart';

class BusinessDashboardScreen extends StatelessWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final jobs = state.customerJobs;
    final completed = jobs.where((j) => j.isComplete).toList();
    final pending = jobs.where((j) => !j.isComplete).length;
    final revenue = completed.fold<double>(
      0,
      (sum, job) => sum + job.request.totalFare,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Business dashboard')),
      drawer: const SwiftLaneDrawer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Welcome, ${state.currentUser?.fullName ?? 'business'}',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            const Chip(
              avatar: Icon(Icons.schedule_rounded, size: 17),
              label: Text('Verification pending'),
            ),
            const SizedBox(height: 18),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.35,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _Metric('Today’s orders', '${jobs.length}', Icons.today_outlined),
                _Metric('Pending', '$pending', Icons.pending_actions_outlined),
                _Metric('Completed', '${completed.length}', Icons.task_alt_rounded),
                _Metric('Order value', 'GHS ${revenue.toStringAsFixed(2)}',
                    Icons.payments_outlined),
              ],
            ),
            const SizedBox(height: 24),
            Text('Delivery analytics',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            _AnalyticsBar(completed: completed.length, total: jobs.length),
            const SizedBox(height: 24),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.receipt_long_outlined),
              title: Text('Invoices'),
              subtitle: Text('Generated invoices will appear after completed orders.'),
            ),
            const ListTile(
              enabled: false,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.groups_outlined),
              title: Text('Employees'),
              subtitle: Text('Coming soon'),
            ),
            const ListTile(
              enabled: false,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.account_tree_outlined),
              title: Text('Multiple branches'),
              subtitle: Text('Coming soon'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Metric(this.label, this.value, this.icon);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.greyLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: AppColors.orangeDark),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: AppColors.grey, fontSize: 11)),
          ],
        ),
      );
}

class _AnalyticsBar extends StatelessWidget {
  final int completed;
  final int total;
  const _AnalyticsBar({required this.completed, required this.total});
  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: progress, minHeight: 10),
        const SizedBox(height: 6),
        Text('${(progress * 100).toStringAsFixed(0)}% completion rate',
            style: const TextStyle(color: AppColors.grey, fontSize: 12)),
      ],
    );
  }
}
