import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class TasksScreen extends StatelessWidget {
  final AppState state;
  const TasksScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final sorted = [...state.tasks]..sort((a, b) {
        if (a.done != b.done) return a.done ? 1 : -1;
        return a.due.compareTo(b.due);
      });
    return Scaffold(
      body: sorted.isEmpty
          ? const EmptyState(
              icon: Icons.event_available,
              message:
                  'لسه مفيش متابعات أو معاينات، ضيف أول واحدة من زرار الإضافة تحت')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final t = sorted[i];
                final overdue = t.isOverdue(DateTime.now());
                final propertyTitle = state.taskPropertyTitle(t);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: CheckboxListTile(
                    value: t.done,
                    onChanged: (v) => state.toggleTask(t, v ?? false),
                    secondary: Icon(
                      t.kind == 'معاينة'
                          ? Icons.visibility
                          : Icons.phone_in_talk,
                      color:
                          overdue ? Theme.of(context).colorScheme.error : null,
                    ),
                    title: Text(
                      t.title,
                      style: TextStyle(
                        decoration: t.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text('${t.kind} · ${state.taskClientName(t)}'
                        '${propertyTitle != null ? ' · $propertyTitle' : ''}'
                        ' · ${formatDate(t.due)}'
                        '${overdue ? ' · متأخرة' : ''}'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskForm(context, state),
        icon: const Icon(Icons.add_task),
        label: const Text('مهمة جديدة'),
      ),
    );
  }

  Future<void> _showTaskForm(BuildContext context, AppState state) async {
    final title = TextEditingController();
    var clientId = state.clients.isNotEmpty ? state.clients.first.id : '';
    var propertyId = '';
    var kind = 'متابعة';
    var due = DateTime.now();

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
                    Text('متابعة / معاينة جديدة',
                        style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    TextField(
                        controller: title,
                        decoration:
                            const InputDecoration(labelText: 'عنوان المهمة')),
                    const SizedBox(height: 12),
                    if (state.clients.isEmpty)
                      const Text('ضيف عميل الأول عشان تربط المهمة بيه.')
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
                    idDropdown(
                      label: 'العقار (اختياري)',
                      value: propertyId,
                      noneLabel: 'بدون عقار',
                      options: [
                        for (final p in state.properties)
                          (id: p.id, label: p.title),
                      ],
                      onChanged: (v) => setSheetState(() => propertyId = v),
                    ),
                    const SizedBox(height: 12),
                    labeledDropdown(
                      label: 'النوع',
                      value: kind,
                      options: const ['متابعة', 'معاينة'],
                      onChanged: (v) => setSheetState(() => kind = v),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month),
                      label: Text('التاريخ: ${formatDate(due)}'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: due,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setSheetState(() => due = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        if (title.text.trim().isEmpty || clientId.isEmpty) {
                          return;
                        }
                        state.addTask(FollowTask(
                          id: '',
                          title: title.text.trim(),
                          clientId: clientId,
                          propertyId: propertyId.isEmpty ? null : propertyId,
                          // Snapshot for display if the client is deleted;
                          // the live name via clientId always wins.
                          clientName: state.clientById(clientId)?.name ?? '',
                          kind: kind,
                          due: due,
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
