import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class PropertiesScreen extends StatefulWidget {
  final AppState state;
  const PropertiesScreen({super.key, required this.state});

  @override
  State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  String query = '';
  String filter = 'الكل';

  IconData iconFor(String type) {
    switch (type) {
      case 'فيلا':
        return Icons.villa;
      case 'أرض':
        return Icons.landscape;
      case 'محل':
        return Icons.storefront;
      case 'دوبلكس':
        return Icons.home_work;
      default:
        return Icons.apartment;
    }
  }

  List<Property> get filtered {
    return widget.state.properties.where((p) {
      final matchesFilter =
          filter == 'الكل' || p.status == filter || p.type == filter;
      final q = query.trim();
      final matchesQuery =
          q.isEmpty || p.title.contains(q) || p.location.contains(q);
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
                hintText: 'دوّر بالعنوان أو المنطقة',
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
                for (final f in ['الكل', ...propertyStatuses, ...propertyTypes])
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
                    icon: Icons.search_off,
                    message: widget.state.properties.isEmpty
                        ? 'لسه مفيش عقارات، ضيف أول عقار من زرار الإضافة تحت'
                        : 'مفيش عقارات مطابقة للبحث')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final p = list[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(child: Icon(iconFor(p.type))),
                          title: Text(p.title),
                          subtitle: Text('${p.location}\n${p.area.round()} م²'
                              '${p.rooms > 0 ? ' · ${p.rooms} غرف' : ''}'
                              ' · سعر المتر ${formatMoney(p.pricePerMeter)} جنيه\n'
                              'السعر: ${formatMoney(p.price)} جنيه'),
                          isThreeLine: true,
                          trailing: Chip(label: Text(p.status)),
                          onTap: () =>
                              showPropertyForm(context, widget.state, p),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPropertyForm(context, widget.state, null),
        icon: const Icon(Icons.add_home),
        label: const Text('عقار جديد'),
      ),
    );
  }
}

Future<void> showPropertyForm(
    BuildContext context, AppState state, Property? existing) async {
  final title = TextEditingController(text: existing?.title ?? '');
  final location = TextEditingController(text: existing?.location ?? '');
  final area =
      TextEditingController(text: existing?.area.round().toString() ?? '');
  final price =
      TextEditingController(text: existing?.price.round().toString() ?? '');
  final rooms = TextEditingController(text: existing?.rooms.toString() ?? '0');
  var type = existing?.type ?? 'شقة';
  var status = existing?.status ?? 'متاح';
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
                  Text(existing == null ? 'عقار جديد' : 'تعديل عقار',
                      style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                      controller: title,
                      decoration:
                          const InputDecoration(labelText: 'عنوان العقار')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: location,
                      decoration: const InputDecoration(labelText: 'الموقع')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: labeledDropdown(
                          label: 'النوع',
                          value: type,
                          options: propertyTypes,
                          onChanged: (v) => setSheetState(() => type = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: labeledDropdown(
                          label: 'الحالة',
                          value: status,
                          options: propertyStatuses,
                          onChanged: (v) => setSheetState(() => status = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                            controller: area,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'المساحة (م²)')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                            controller: rooms,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'الغرف')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                      controller: price,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'السعر (جنيه)')),
                  const SizedBox(height: 20),
                  FormErrorText(message: error),
                  FilledButton(
                    onPressed: () {
                      final parsedArea = double.tryParse(area.text.trim()) ?? 0;
                      final parsedPrice =
                          double.tryParse(price.text.trim()) ?? 0;
                      final validationError = validatePropertyInput(
                          title: title.text,
                          area: parsedArea,
                          price: parsedPrice);
                      if (validationError != null) {
                        setSheetState(() => error = validationError);
                        return;
                      }
                      final property = Property(
                        id: existing?.id ?? '',
                        title: title.text.trim(),
                        type: type,
                        area: parsedArea,
                        price: parsedPrice,
                        location: location.text.trim(),
                        status: status,
                        rooms: int.tryParse(rooms.text.trim()) ?? 0,
                      );
                      if (existing == null) {
                        state.addProperty(property);
                      } else {
                        state.updateProperty(property);
                      }
                      Navigator.pop(ctx);
                    },
                    child: const Text('حفظ'),
                  ),
                  if (existing != null)
                    TextButton.icon(
                      onPressed: () async {
                        final dealCount =
                            state.dealCountForProperty(existing.id);
                        if (dealCount > 0) {
                          await showDeleteBlockedByDeals(
                              ctx, existing.title, dealCount);
                          return;
                        }
                        if (await confirmDelete(ctx, existing.title)) {
                          state.deleteProperty(existing.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('حذف العقار'),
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
