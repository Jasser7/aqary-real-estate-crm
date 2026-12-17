import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const StatCard(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.secondary, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}

Future<bool> confirmDelete(BuildContext context, String name) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('تأكيد الحذف'),
      content: Text('متأكد إنك عايز تحذف «$name»؟'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف')),
      ],
    ),
  );
  return result ?? false;
}

Widget labeledDropdown({
  required String label,
  required String value,
  required List<String> options,
  required ValueChanged<String> onChanged,
}) {
  return DropdownButtonFormField<String>(
    value: value,
    decoration: InputDecoration(labelText: label),
    items:
        options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
    onChanged: (v) {
      if (v != null) onChanged(v);
    },
  );
}

/// Dropdown over entities: the value is the entity id, the label is its
/// display name, so renaming the entity never breaks the link. An
/// empty-string value means "none" and is only offered when [noneLabel]
/// is given.
Widget idDropdown({
  required String label,
  required String value,
  required List<({String id, String label})> options,
  required ValueChanged<String> onChanged,
  String? noneLabel,
}) {
  return DropdownButtonFormField<String>(
    value: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      if (noneLabel != null)
        DropdownMenuItem(value: '', child: Text(noneLabel)),
      for (final o in options)
        DropdownMenuItem(value: o.id, child: Text(o.label)),
    ],
    onChanged: (v) {
      if (v != null) onChanged(v);
    },
  );
}
