import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
                          leading: p.photos.isEmpty
                              ? CircleAvatar(child: Icon(iconFor(p.type)))
                              : _PropertyThumb(
                                  photo: p.photos.first,
                                  count: p.photos.length,
                                  onTap: () => showPropertyPhotos(
                                      context, p.title, p.photos),
                                ),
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
  final photos = List<String>.of(existing?.photos ?? const []);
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
                  const SizedBox(height: 16),
                  _PhotoStrip(
                    photos: photos,
                    onAdd: () async {
                      if (!canAddPropertyPhoto(photos.length)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                            content: Text(
                                'وصلت للحد الأقصى: $maxPropertyPhotos صور لكل عقار.')));
                        return;
                      }
                      try {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1200,
                          imageQuality: 80,
                        );
                        if (picked == null) return; // User cancelled.
                        final bytes = await picked.readAsBytes();
                        if (!ctx.mounted) return;
                        final encoded = base64Encode(bytes);
                        if (!photoFitsStorageLimit(photos, encoded)) {
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                              content: Text(
                                  'حجم الصور كبير على التخزين — احذف صورة أو اختر صورة أصغر.')));
                          return;
                        }
                        setSheetState(() => photos.add(encoded));
                      } catch (_) {
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                            content:
                                Text('معرفناش نفتح معرض الصور، جرّب تاني.')));
                      }
                    },
                    onRemove: (i) => setSheetState(() => photos.removeAt(i)),
                    onTapPhoto: (i) => showPropertyPhotos(
                        ctx, title.text.trim(), photos,
                        initialIndex: i),
                  ),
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
                        photos: photos,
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

/// Decodes a base64 photo, falling back to a placeholder icon when the
/// stored data is missing or corrupted.
Widget _photoImage(String photo, {BoxFit fit = BoxFit.cover}) {
  try {
    return Image.memory(
      base64Decode(photo),
      fit: fit,
      errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
    );
  } catch (_) {
    return const _PhotoPlaceholder();
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.broken_image_outlined, color: scheme.outline),
    );
  }
}

/// First-photo thumbnail on the property card, with a count badge when
/// the property has more than one photo.
class _PropertyThumb extends StatelessWidget {
  final String photo;
  final int count;
  final VoidCallback onTap;
  const _PropertyThumb(
      {required this.photo, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _photoImage(photo),
              if (count > 1)
                PositionedDirectional(
                  bottom: 2,
                  end: 2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$count',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal photo strip inside the property form: thumbnails with a
/// remove button each, plus an add-photo tile.
class _PhotoStrip extends StatelessWidget {
  final List<String> photos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onTapPhoto;
  const _PhotoStrip({
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    required this.onTapPhoto,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('صور العقار (اختياري)',
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis),
            ),
            Text('${photos.length} / $maxPropertyPhotos',
                style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < photos.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: () => onTapPhoto(i),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                              width: 72,
                              height: 72,
                              child: _photoImage(photos[i])),
                        ),
                      ),
                      PositionedDirectional(
                        top: 2,
                        end: 2,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => onRemove(i),
                            child: const Padding(
                              padding: EdgeInsets.all(3),
                              child: Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          color: theme.colorScheme.primary),
                      const SizedBox(height: 4),
                      Text('ضيف صورة', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text('الحد الأقصى $maxPropertyPhotos صور، وبتتحفظ على الجهاز بس.',
            style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// Full-screen swipeable viewer for a property's photos.
Future<void> showPropertyPhotos(
  BuildContext context,
  String title,
  List<String> photos, {
  int initialIndex = 0,
}) {
  if (photos.isEmpty) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _PhotoViewerPage(
          title: title, photos: photos, initialIndex: initialIndex),
    ),
  );
}

class _PhotoViewerPage extends StatefulWidget {
  final String title;
  final List<String> photos;
  final int initialIndex;
  const _PhotoViewerPage(
      {required this.title, required this.photos, required this.initialIndex});

  @override
  State<_PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<_PhotoViewerPage> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title.isEmpty ? 'صور العقار' : widget.title),
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.photos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Center(
              child: _photoImage(widget.photos[i], fit: BoxFit.contain),
            ),
          ),
          if (widget.photos.length > 1)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${_page + 1} / ${widget.photos.length}',
                      style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
