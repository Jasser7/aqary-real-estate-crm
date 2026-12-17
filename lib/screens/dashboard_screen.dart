import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  final AppState state;
  const DashboardScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final stages = state.leadsByStage;
    final statuses = state.propertiesByStatus;
    final maxStage = stages.values.fold(1, (a, b) => a > b ? a : b);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.profile != null) ...[
          Text(state.profile!.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(
            state.profile!.phone.isEmpty
                ? state.profile!.city
                : '${state.profile!.city} · ${state.profile!.phone}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
        ],
        Text('نظرة عامة على الشغل',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (state.clients.isEmpty &&
            state.properties.isEmpty &&
            state.tasks.isEmpty &&
            state.deals.isEmpty) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.rocket_launch_outlined),
              title: const Text('لسه بنبدأ من الصفر'),
              subtitle: const Text(
                  'ضيف أول عميل من تبويب العملاء وأول عقار من تبويب العقارات، والإحصائيات هتتحدث لوحدها.'),
            ),
          ),
          const SizedBox(height: 16),
        ],
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            StatCard(
                icon: Icons.people,
                label: 'إجمالي العملاء',
                value: '${state.clients.length}'),
            StatCard(
                icon: Icons.apartment,
                label: 'عقارات متاحة',
                value: '${statuses['متاح'] ?? 0}'),
            StatCard(
                icon: Icons.payments,
                label: 'قيمة العقارات المتاحة (جنيه)',
                value: formatMoney(state.availableValue)),
            StatCard(
                icon: Icons.account_balance_wallet,
                label: 'ميزانيات المشترين النشطين (جنيه)',
                value: formatMoney(state.buyerBudgets)),
            StatCard(
                icon: Icons.monetization_on,
                label: 'إجمالي العمولات (جنيه)',
                value: formatMoney(state.totalCommission)),
            StatCard(
                icon: Icons.receipt_long,
                label: 'عدد الصفقات',
                value: '${state.deals.length}'),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('العملاء حسب المرحلة',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final stage in clientStages) ...[
                  Row(
                    children: [
                      SizedBox(width: 90, child: Text(stage)),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (stages[stage] ?? 0) / maxStage,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${stages[stage] ?? 0}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('العقارات حسب الحالة',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in propertyStatuses)
                      Chip(
                        avatar: Icon(
                            s == 'متاح'
                                ? Icons.check_circle
                                : s == 'محجوز'
                                    ? Icons.lock_clock
                                    : Icons.sell,
                            size: 18),
                        label: Text('$s: ${statuses[s] ?? 0}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (state.overdueTasks.isNotEmpty)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.warning_amber),
              title: Text('عندك ${state.overdueTasks.length} متابعة متأخرة'),
              subtitle: Text(state.overdueTasks.map((t) => t.title).join('، ')),
            ),
          ),
        const SizedBox(height: 12),
        Text('مهام النهاردة', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (state.todayTasks.isEmpty)
          const Text('مفيش مهام مجدولة للنهاردة.')
        else
          for (final t in state.todayTasks)
            Card(
              child: ListTile(
                leading: Icon(t.kind == 'معاينة'
                    ? Icons.visibility
                    : Icons.phone_in_talk),
                title: Text(t.title),
                subtitle: Text('${t.kind} — ${state.taskClientName(t)}'),
              ),
            ),
      ],
    );
  }
}
