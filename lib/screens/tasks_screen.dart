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
              icon: Icons.event_available, message: 'مفيش متابعات أو معاينات')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final t = sorted[i];
                final overdue = t.isOverdue(DateTime.now());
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
                    subtitle: Text(
                        '${t.kind} · ${t.clientName} · ${formatDate(t.due)}'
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
    final clientName = TextEditingController(
        text: state.clients.isNotEmpty ? state.clients.first.name : '');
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
                  TextField(
                      controller: clientName,
                      decoration:
                          const InputDecoration(labelText: 'اسم العميل')),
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
                      if (title.text.trim().isEmpty) return;
                      state.addTask(FollowTask(
                        id: '',
                        title: title.text.trim(),
                        clientName: clientName.text.trim(),
                        kind: kind,
                        due: due,
                      ));
                      Navigator.pop(ctx);
                    },
                    child: const Text('حفظ'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
