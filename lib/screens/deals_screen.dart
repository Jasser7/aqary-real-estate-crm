import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class DealsScreen extends StatelessWidget {
  final AppState state;
  const DealsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final sorted = [...state.deals]..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      body: sorted.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long,
              message:
                  'لسه مفيش صفقات متسجلة، أول صفقة تقفل سجلها من زرار الإضافة تحت')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final d = sorted[i];
                final clientName =
                    state.clientById(d.clientId)?.name ?? 'عميل محذوف';
                final propertyTitle =
                    state.propertyById(d.propertyId)?.title ?? 'عقار محذوف';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.payments)),
                    title: Text(clientName),
                    subtitle: Text('$propertyTitle\n'
                        'القيمة: ${formatMoney(d.value)} جنيه · '
                        'العمولة ${_rateLabel(d.commissionRate)}% = '
                        '${formatMoney(d.commissionAmount)} جنيه\n'
                        '${formatDate(d.date)}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'حذف الصفقة',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        if (await confirmDelete(context, clientName)) {
                          state.deleteDeal(d.id);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDealForm(context, state),
        icon: const Icon(Icons.add),
        label: const Text('صفقة جديدة'),
      ),
    );
  }

  Future<void> _showDealForm(BuildContext context, AppState state) async {
    final value = TextEditingController();
    final rate = TextEditingController(text: '2.5');
    var clientId = state.clients.isNotEmpty ? state.clients.first.id : '';
    var propertyId =
        state.properties.isNotEmpty ? state.properties.first.id : '';
    var date = DateTime.now();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('صفقة جديدة',
                        style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    if (state.clients.isEmpty)
                      const Text('ضيف عميل الأول عشان تسجل الصفقة.')
                    else
                      idDropdown(
                        label: 'العميل',
                        value: clientId,
                        options: [
                          for (final c in state.clients)
                            (id: c.id, label: c.name),
                        ],
                        onChanged: (v) => setSheetState(() => clientId = v),
                      ),
                    const SizedBox(height: 12),
                    if (state.properties.isEmpty)
                      const Text('ضيف عقار الأول عشان تسجل الصفقة.')
                    else
                      idDropdown(
                        label: 'العقار',
                        value: propertyId,
                        options: [
                          for (final p in state.properties)
                            (id: p.id, label: p.title),
                        ],
                        onChanged: (v) => setSheetState(() => propertyId = v),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                              controller: value,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  labelText: 'قيمة الصفقة (جنيه)')),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                              controller: rate,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                  labelText: 'نسبة العمولة (%)')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text('التاريخ: ${formatDate(date)}'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setSheetState(() => date = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        final parsedValue =
                            double.tryParse(value.text.trim()) ?? 0;
                        final parsedRate =
                            double.tryParse(rate.text.trim()) ?? -1;
                        if (clientId.isEmpty ||
                            propertyId.isEmpty ||
                            parsedValue <= 0 ||
                            parsedRate < 0) {
                          return;
                        }
                        state.addDeal(Deal(
                          id: '',
                          clientId: clientId,
                          propertyId: propertyId,
                          value: parsedValue,
                          commissionRate: parsedRate,
                          date: date,
                        ));
                        Navigator.pop(ctx);
                      },
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// 2.0 → "2", 2.5 → "2.5".
String _rateLabel(double rate) =>
    rate == rate.roundToDouble() ? '${rate.round()}' : '$rate';
