import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// First-run flow: a short labeled example showing how the app looks,
/// then the broker profile form. The sample figures below are display
/// only — they are never written to storage or mixed with real data.
/// After setup, the app starts completely empty.
class SetupScreen extends StatefulWidget {
  final AppState state;
  const SetupScreen({super.key, required this.state});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _pageController = PageController();
  int _page = 0;
  static const _examplePages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToForm() {
    _pageController.animateToPage(
      _examplePages,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  const _ExamplePage(
                    icon: Icons.dashboard,
                    title: 'كده التطبيق بيشتغل',
                    body:
                        'دي لوحة الشغل: هتشوف عملاءك وعقاراتك وصفقاتك وعمولاتك في مكان واحد. الأرقام اللي تحت دي مثال للتوضيح بس.',
                    samples: [
                      ('إجمالي العملاء', '12'),
                      ('عقارات متاحة', '8'),
                      ('إجمالي العمولات (جنيه)', '245,000'),
                      ('عدد الصفقات', '3'),
                    ],
                  ),
                  const _ExamplePage(
                    icon: Icons.people,
                    title: 'عملاءك ومراحلهم',
                    body:
                        'كل عميل له مرحلة: جديد، تواصل، معاينة، تفاوض، لحد تم الإغلاق. وكل عقار بيتحسب سعر متره تلقائيًا.',
                    samples: [
                      ('أحمد محمود — مشتري', 'معاينة'),
                      ('سارة عبد الرحمن — بائع', 'تفاوض'),
                      ('شقة التجمع الخامس 150 م²', '30,000 جنيه/م²'),
                    ],
                  ),
                  const _ExamplePage(
                    icon: Icons.event_note,
                    title: 'متابعات ومعاينات',
                    body:
                        'سجّل المتابعات والمعاينات بتواريخها، والتطبيق هينبهك للمتأخر منها. ولما صفقة تقفل، سجلها وعمولتها هتتحسب لوحدها.',
                    samples: [
                      ('معاينة شقة التجمع — بكرة', 'معاينة'),
                      ('متابعة عميل الشيخ زايد', 'متابعة'),
                      ('صفقة 4,500,000 × 2.5%', '112,500 جنيه'),
                    ],
                  ),
                  _ProfileForm(state: widget.state),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i <= _examplePages; i++)
                        Container(
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          width: _page == i ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == i
                                ? Theme.of(context).colorScheme.secondary
                                : Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (_page < _examplePages) ...[
                    TextButton(
                      onPressed: _goToForm,
                      child: const Text('تخطي المثال'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _pageController.nextPage(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      ),
                      child: Text(_page == _examplePages - 1
                          ? 'ابدأ الإعداد'
                          : 'التالي'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamplePage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final List<(String, String)> samples;
  const _ExamplePage({
    required this.icon,
    required this.title,
    required this.body,
    required this.samples,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Icon(icon, size: 72, color: scheme.secondary),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Chip(
              avatar: const Icon(Icons.lightbulb_outline, size: 18),
              label: const Text('مثال للتوضيح'),
              backgroundColor: scheme.secondaryContainer,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(body, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        for (final (label, value) in samples)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(label),
              trailing: Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'الأرقام دي مثال بس ومش هتتسجل عندك. بعد الإعداد هتبدأ من الصفر ببياناتك انت.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The broker profile form, used both as the last setup step and from
/// settings to edit the profile later.
class ProfileForm extends StatefulWidget {
  final AppState state;
  final VoidCallback? onSaved;
  const ProfileForm({super.key, required this.state, this.onSaved});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final name = TextEditingController(text: widget.state.profile?.name);
  late final city = TextEditingController(text: widget.state.profile?.city);
  late final phone = TextEditingController(text: widget.state.profile?.phone);
  String? error;

  @override
  void dispose() {
    name.dispose();
    city.dispose();
    phone.dispose();
    super.dispose();
  }

  void _save() {
    final message = validateProfileInput(
      name: name.text,
      city: city.text,
      phone: phone.text,
    );
    if (message != null) {
      setState(() => error = message);
      return;
    }
    widget.state.saveProfile(BrokerProfile(
      name: name.text,
      city: city.text,
      phone: phone.text,
    ));
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isSetup = widget.state.profile == null;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.apartment,
            size: 72, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(height: 16),
        Text(
          isSetup ? 'أهلًا بيك في عقاري' : 'بيانات المكتب',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          isSetup
              ? 'قولنا اسم المكتب أو اسمك كوسيط ومنطقة شغلك، وبعدها هتبدأ من الصفر: عملاء وعقارات وصفقات بتوعك انت بس.'
              : 'عدّل اسم المكتب أو منطقة الشغل أو رقم الموبايل.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FormErrorText(message: error),
        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'اسم المكتب أو اسمك كوسيط',
            prefixIcon: Icon(Icons.storefront),
          ),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: city,
          decoration: const InputDecoration(
            labelText: 'المدينة أو منطقة العمل',
            prefixIcon: Icon(Icons.location_city),
          ),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: phone,
          decoration: const InputDecoration(
            labelText: 'رقم الموبايل (اختياري)',
            prefixIcon: Icon(Icons.phone),
          ),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: Text(isSetup ? 'ابدأ' : 'حفظ'),
        ),
      ],
    );
  }
}

class _ProfileForm extends StatelessWidget {
  final AppState state;
  const _ProfileForm({required this.state});

  @override
  Widget build(BuildContext context) => ProfileForm(state: state);
}

/// Settings: edit the broker profile and toggle dark mode.
class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, child) => Column(
          children: [
            Expanded(
              child: ProfileForm(
                state: state,
                onSaved: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('اتحفظت البيانات')),
                  );
                },
              ),
            ),
            SwitchListTile(
              title: const Text('الوضع الليلي'),
              value: state.darkMode,
              onChanged: state.toggleDark,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
