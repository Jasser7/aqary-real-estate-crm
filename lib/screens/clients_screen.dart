import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class ClientsScreen extends StatefulWidget {
  final AppState state;
  const ClientsScreen({super.key, required this.state});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  String query = '';
  String filter = 'الكل';

  List<Client> get filtered {
    return widget.state.clients.where((c) {
      final matchesFilter =
          filter == 'الكل' || c.type == filter || c.stage == filter;
      final q = query.trim();
      final matchesQuery = q.isEmpty ||
          c.name.contains(q) ||
          c.phone.contains(q) ||
          c.interest.contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = filtered;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'دوّر بالاسم أو رقم الموبايل أو الاهتمام',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final f in ['الكل', 'مشتري', 'بائع', ...clientStages])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: FilterChip(
                      label: Text(f),
                      selected: filter == f,
                      onSelected: (_) => setState(() => filter = f),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.person_search,
                    message: widget.state.clients.isEmpty
                        ? 'لسه مفيش عملاء، ضيف أول عميل من زرار الإضافة تحت'
                        : 'مفيش عملاء مطابقين للبحث')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final c = list[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(c.type == 'مشتري'
                                ? Icons.shopping_bag
                                : Icons.sell),
                          ),
                          title: Text(c.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c.type} · ${c.phone}\n${c.interest}\n'
                                  'الميزانية: ${formatMoney(c.budget)} جنيه'),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: 'اتصال',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _launchPhoneAction(
                                      context,
                                      uri: callUri(c.phone),
                                      failureMessage:
                                          'مش قادر أفتح تطبيق الاتصال على الجهاز ده.',
                                    ),
                                    icon: const Icon(Icons.call),
                                  ),
                                  IconButton(
                                    tooltip: 'واتساب',
                                    visualDensity: VisualDensity.compact,
                                    color: const Color(0xFF128C7E),
                                    onPressed: () => _launchPhoneAction(
                                      context,
                                      uri: whatsAppUri(c.phone),
                                      failureMessage:
                                          'مش قادر أفتح واتساب، اتأكد إنه متثبت على الجهاز.',
                                    ),
                                    icon: const Icon(Icons.chat),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Chip(label: Text(c.stage)),
                          onTap: () => showClientForm(context, widget.state, c),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showClientForm(context, widget.state, null),
        icon: const Icon(Icons.person_add),
        label: const Text('عميل جديد'),
      ),
    );
  }
}

/// Opens the dialer or WhatsApp for a client, showing an Arabic SnackBar
/// instead of crashing when the number is invalid or launching fails.
Future<void> _launchPhoneAction(
  BuildContext context, {
  required Uri? uri,
  required String failureMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  if (uri == null) {
    messenger.showSnackBar(const SnackBar(
        content:
            Text('رقم الموبايل ده مش مظبوط، عدّله الأول من كارت العميل.')));
    return;
  }
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched) {
    messenger.showSnackBar(SnackBar(content: Text(failureMessage)));
  }
}

Future<void> showClientForm(
    BuildContext context, AppState state, Client? existing) async {
  final name = TextEditingController(text: existing?.name ?? '');
  final phone = TextEditingController(text: existing?.phone ?? '');
  final budget =
      TextEditingController(text: existing?.budget.round().toString() ?? '');
  final interest = TextEditingController(text: existing?.interest ?? '');
  var type = existing?.type ?? 'مشتري';
  var stage = existing?.stage ?? 'جديد';
  String? error;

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
                  Text(existing == null ? 'عميل جديد' : 'تعديل عميل',
                      style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'الاسم')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'رقم الموبايل')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: labeledDropdown(
                          label: 'النوع',
                          value: type,
                          options: const ['مشتري', 'بائع'],
                          onChanged: (v) => setSheetState(() => type = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: labeledDropdown(
                          label: 'المرحلة',
                          value: stage,
                          options: clientStages,
                          onChanged: (v) => setSheetState(() => stage = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                      controller: budget,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'الميزانية (جنيه)')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: interest,
                      decoration: const InputDecoration(labelText: 'مهتم بـ')),
                  const SizedBox(height: 20),
                  FormErrorText(message: error),
                  FilledButton(
                    onPressed: () {
                      final validationError = validateClientInput(
                          name: name.text, phone: phone.text);
                      if (validationError != null) {
                        setSheetState(() => error = validationError);
                        return;
                      }
                      final client = Client(
                        id: existing?.id ?? '',
                        name: name.text.trim(),
                        phone: phone.text.trim(),
                        type: type,
                        budget: double.tryParse(budget.text.trim()) ?? 0,
                        interest: interest.text.trim(),
                        stage: stage,
                      );
                      if (existing == null) {
                        state.addClient(client);
                      } else {
                        state.updateClient(client);
                      }
                      Navigator.pop(ctx);
                    },
                    child: const Text('حفظ'),
                  ),
                  if (existing != null)
                    TextButton.icon(
                      onPressed: () async {
                        final dealCount = state.dealCountForClient(existing.id);
                        if (dealCount > 0) {
                          await showDeleteBlockedByDeals(
                              ctx, existing.name, dealCount);
                          return;
                        }
                        if (await confirmDelete(ctx, existing.name)) {
                          state.deleteClient(existing.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('حذف العميل'),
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
