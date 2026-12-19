import 'dart:convert';

import 'package:aqary_real_estate_crm/main.dart';
import 'package:aqary_real_estate_crm/models/models.dart';
import 'package:aqary_real_estate_crm/screens/clients_screen.dart';
import 'package:aqary_real_estate_crm/screens/properties_screen.dart';
import 'package:aqary_real_estate_crm/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  test('client JSON round-trip keeps every field', () {
    final client = Client(
      id: 'c1',
      name: 'أحمد محمود',
      phone: '01001234567',
      type: 'مشتري',
      budget: 4500000,
      interest: 'شقة في التجمع',
      stage: 'معاينة',
    );
    final restored = Client.fromJson(client.toJson());
    expect(restored.name, client.name);
    expect(restored.budget, client.budget);
    expect(restored.stage, client.stage);
  });

  test('price per meter is computed from price and area', () {
    final property = Property(
      id: 'p1',
      title: 'شقة',
      type: 'شقة',
      area: 100,
      price: 3000000,
      location: 'مدينة نصر',
      status: 'متاح',
      rooms: 3,
    );
    expect(property.pricePerMeter, 30000);
  });

  test('pipeline counts keep empty stages present', () {
    final counts = countBy<Client>(
      [
        Client(
            id: '1',
            name: 'أ',
            phone: '0',
            type: 'مشتري',
            budget: 1,
            interest: '',
            stage: 'جديد'),
      ],
      clientStages,
      (c) => c.stage,
    );
    expect(counts['جديد'], 1);
    expect(counts['تفاوض'], 0);
  });

  test('overdue task detection ignores done tasks', () {
    final now = DateTime(2026, 1, 10);
    final task = FollowTask(
      id: 't1',
      title: 'متابعة',
      clientName: 'سارة',
      kind: 'متابعة',
      due: DateTime(2026, 1, 9),
    );
    expect(task.isOverdue(now), isTrue);
    task.done = true;
    expect(task.isOverdue(now), isFalse);
  });

  test('money formatting groups thousands', () {
    expect(formatMoney(4950000), '4,950,000');
  });

  test('legacy task JSON with only clientName still loads', () {
    final task = FollowTask.fromJson({
      'id': 't9',
      'title': 'متابعة قديمة',
      'clientName': 'سارة عبد الرحمن',
      'kind': 'متابعة',
      'due': '2026-01-09T12:00:00.000',
      'done': false,
    });
    expect(task.clientName, 'سارة عبد الرحمن');
    expect(task.clientId, isNull);
    expect(task.propertyId, isNull);
  });

  test('task JSON round-trip keeps client and property ids', () {
    final task = FollowTask(
      id: 't10',
      title: 'معاينة شقة التجمع الخامس',
      clientId: 'c1',
      propertyId: 'p1',
      clientName: 'أحمد محمود الشاذلي',
      kind: 'معاينة',
      due: DateTime(2026, 1, 10, 12),
    );
    final restored = FollowTask.fromJson(task.toJson());
    expect(restored.clientId, 'c1');
    expect(restored.propertyId, 'p1');
    expect(restored.clientName, 'أحمد محمود الشاذلي');
    expect(restored.due, task.due);
  });

  test('deal commission is value times rate percent', () {
    final deal = Deal(
      id: 'd1',
      clientId: 'c5',
      propertyId: 'p6',
      value: 5600000,
      commissionRate: 2.5,
      date: DateTime(2026, 1, 5),
    );
    expect(deal.commissionAmount, 140000);
  });

  test('deal JSON round-trip keeps every field', () {
    final deal = Deal(
      id: 'd2',
      clientId: 'c3',
      propertyId: 'p2',
      value: 18000000,
      commissionRate: 2,
      date: DateTime(2026, 1, 12, 12),
    );
    final restored = Deal.fromJson(deal.toJson());
    expect(restored.clientId, deal.clientId);
    expect(restored.propertyId, deal.propertyId);
    expect(restored.value, deal.value);
    expect(restored.commissionRate, deal.commissionRate);
    expect(restored.date, deal.date);
    expect(restored.commissionAmount, 360000);
  });

  AppState stateWithClientAndProperty() {
    final state = AppState();
    state.clients = [
      Client(
        id: 'c1',
        name: 'أحمد محمود',
        phone: '01001234567',
        type: 'مشتري',
        budget: 4500000,
        interest: 'شقة في التجمع',
        stage: 'تفاوض',
      ),
    ];
    state.properties = [
      Property(
        id: 'p1',
        title: 'شقة التجمع الخامس',
        type: 'شقة',
        area: 150,
        price: 4500000,
        location: 'التجمع الخامس',
        status: 'متاح',
        rooms: 3,
      ),
    ];
    return state;
  }

  Deal sampleDeal() => Deal(
        id: '',
        clientId: 'c1',
        propertyId: 'p1',
        value: 4500000,
        commissionRate: 2.5,
        date: DateTime(2026, 1, 15),
      );

  test('saving a deal marks property sold and client closed', () {
    final state = stateWithClientAndProperty();

    state.addDeal(sampleDeal());

    expect(state.deals, hasLength(1));
    expect(state.properties.single.status, 'مباع');
    expect(state.clients.single.stage, 'تم الإغلاق');
    expect(state.totalCommission, 112500);
  });

  test('client and property with deals cannot be deleted', () {
    final state = stateWithClientAndProperty();
    state.addDeal(sampleDeal());

    expect(state.dealCountForClient('c1'), 1);
    expect(state.dealCountForProperty('p1'), 1);
    expect(state.deleteClient('c1'), isFalse);
    expect(state.deleteProperty('p1'), isFalse);
    expect(state.clients, hasLength(1));
    expect(state.properties, hasLength(1));
    expect(state.totalCommission, 112500);

    state.deleteDeal(state.deals.single.id);
    expect(state.deleteClient('c1'), isTrue);
    expect(state.deleteProperty('p1'), isTrue);
    expect(state.clients, isEmpty);
    expect(state.properties, isEmpty);
  });

  test('client validation requires name and sane phone', () {
    expect(validateClientInput(name: '', phone: '01001234567'), isNotNull);
    expect(validateClientInput(name: 'أحمد', phone: ''), isNotNull);
    expect(validateClientInput(name: 'أحمد', phone: '123'), isNotNull);
    expect(validateClientInput(name: 'أحمد', phone: '0100abc4567'), isNotNull);
    expect(validateClientInput(name: 'أحمد', phone: '0100 123 4567'), isNull);
    expect(
        validateClientInput(name: 'أحمد', phone: '+20 100 123 4567'), isNull);
  });

  test('property validation requires title, positive area and price', () {
    expect(validatePropertyInput(title: '', area: 100, price: 1000), isNotNull);
    expect(
        validatePropertyInput(title: 'شقة', area: 0, price: 1000), isNotNull);
    expect(
        validatePropertyInput(title: 'شقة', area: 100, price: -1), isNotNull);
    expect(validatePropertyInput(title: 'شقة', area: 100, price: 1000), isNull);
  });

  test('phone normalization converts Egyptian local to international', () {
    expect(normalizePhone('01001234567'), '201001234567');
    expect(normalizePhone('+20 100 123 4567'), '201001234567');
    expect(normalizePhone('00201001234567'), '201001234567');
    expect(normalizePhone('201001234567'), '201001234567');
    expect(normalizePhone('0100-123-4567'), '201001234567');
    expect(normalizePhone('(0100) 123 4567'), '201001234567');
    expect(normalizePhone('٠١٠٠١٢٣٤٥٦٧'), '201001234567');
  });

  test('phone normalization preserves non-Egyptian country codes', () {
    expect(normalizePhone('+1 415 555 0132'), '14155550132');
    expect(normalizePhone('+966 55 123 4567'), '966551234567');
  });

  test('phone normalization rejects clearly invalid numbers', () {
    expect(normalizePhone('0123'), isNull);
    expect(normalizePhone('0100123456'), isNull); // mobile missing a digit
    expect(normalizePhone(''), isNull);
    expect(normalizePhone('اتصل بيا'), isNull);
    expect(normalizePhone('+20 100'), isNull);
  });

  test('whatsapp and call uris use the normalized number', () {
    expect(whatsAppUri('01001234567').toString(), 'https://wa.me/201001234567');
    expect(callUri('01001234567').toString(), 'tel:+201001234567');
    expect(whatsAppUri('0123'), isNull);
    expect(callUri('0123'), isNull);
  });

  test('profile validation requires name and city, phone optional', () {
    expect(validateProfileInput(name: '', city: 'القاهرة'), isNotNull);
    expect(validateProfileInput(name: 'مكتب النور', city: ' '), isNotNull);
    expect(validateProfileInput(name: 'مكتب النور', city: 'القاهرة'), isNull);
    expect(
        validateProfileInput(
            name: 'مكتب النور', city: 'القاهرة', phone: '0100 123 4567'),
        isNull);
    expect(
        validateProfileInput(name: 'مكتب النور', city: 'القاهرة', phone: '123'),
        isNotNull);
  });

  test('fresh install needs setup and starts completely empty', () async {
    final state = AppState();
    await state.load();

    expect(state.needsSetup, isTrue);
    expect(state.profile, isNull);
    expect(state.clients, isEmpty);
    expect(state.properties, isEmpty);
    expect(state.tasks, isEmpty);
    expect(state.deals, isEmpty);
    expect(state.availableValue, 0);
    expect(state.buyerBudgets, 0);
    expect(state.totalCommission, 0);
  });

  test('saving the profile persists and skips setup on reload', () async {
    final state = AppState();
    await state.load();
    state.saveProfile(BrokerProfile(
        name: ' مكتب النور ', city: ' التجمع الخامس ', phone: '01001234567'));
    // _save is fire-and-forget; give it a turn to land.
    await Future<void>.delayed(Duration.zero);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.needsSetup, isFalse);
    expect(reloaded.profile?.name, 'مكتب النور');
    expect(reloaded.profile?.city, 'التجمع الخامس');
    expect(reloaded.profile?.phone, '01001234567');
    expect(reloaded.clients, isEmpty);
  });

  test('existing data without a profile is kept, setup shown once', () async {
    SharedPreferences.setMockInitialValues({
      'aqary_data_v1': jsonEncode({
        'clients': [
          Client(
            id: 'c1',
            name: 'أحمد محمود',
            phone: '01001234567',
            type: 'مشتري',
            budget: 4500000,
            interest: 'شقة في التجمع',
            stage: 'معاينة',
          ).toJson(),
        ],
        'properties': [],
        'tasks': [],
        'deals': [],
        'darkMode': true,
      }),
    });

    final state = AppState();
    await state.load();
    expect(state.needsSetup, isTrue);
    expect(state.clients, hasLength(1));
    expect(state.darkMode, isTrue);

    state.saveProfile(BrokerProfile(name: 'مكتب النور', city: 'القاهرة'));
    await Future<void>.delayed(Duration.zero);

    final reloaded = AppState();
    await reloaded.load();
    expect(reloaded.needsSetup, isFalse);
    expect(reloaded.clients, hasLength(1));
    expect(reloaded.clients.single.name, 'أحمد محمود');
  });

  testWidgets('first launch shows labeled example, then setup, then empty app',
      (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AqaryApp(state: state));
    await tester.pumpAndSettle();

    // Example step, clearly labeled, sample figures visible.
    expect(find.text('مثال للتوضيح'), findsOneWidget);
    expect(find.text('كده التطبيق بيشتغل'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.text('تخطي المثال'));
    await tester.pumpAndSettle();

    // Setup form.
    expect(find.text('أهلًا بيك في عقاري'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'مكتب النور');
    await tester.enterText(fields.at(1), 'التجمع الخامس');
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();

    // Real app, empty: sample figures are gone, totals are zero.
    expect(state.needsSetup, isFalse);
    expect(state.clients, isEmpty);
    expect(find.text('مكتب النور'), findsOneWidget);
    expect(find.text('لسه بنبدأ من الصفر'), findsOneWidget);
    expect(find.text('12'), findsNothing);
    expect(find.text('245,000'), findsNothing);
  });

  testWidgets('setup validation blocks empty name and city', (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AqaryApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي المثال'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();

    expect(state.needsSetup, isTrue);
    expect(find.text('اكتب اسم المكتب أو اسمك كوسيط الأول.'), findsOneWidget);
  });

  testWidgets('client card shows call and whatsapp actions', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.addClient(Client(
      id: '',
      name: 'أحمد محمود',
      phone: '0123',
      type: 'مشتري',
      budget: 4500000,
      interest: 'شقة في التجمع',
      stage: 'معاينة',
    ));
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: ClientsScreen(state: state),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.call), findsOneWidget);
    expect(find.byIcon(Icons.chat), findsOneWidget);
    expect(find.byTooltip('اتصال'), findsOneWidget);
    expect(find.byTooltip('واتساب'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Invalid number: Arabic SnackBar instead of launching or crashing.
    await tester.tap(find.byIcon(Icons.chat));
    await tester.pumpAndSettle();
    expect(find.text('رقم الموبايل ده مش مظبوط، عدّله الأول من كارت العميل.'),
        findsOneWidget);
  });
  // 1x1 transparent PNG, used as stand-in photo data.
  const tinyPng =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';

  Property sampleProperty({List<String>? photos}) => Property(
        id: 'p1',
        title: 'شقة في التجمع',
        type: 'شقة',
        area: 120,
        price: 4500000,
        location: 'التجمع الخامس',
        status: 'متاح',
        rooms: 3,
        photos: photos,
      );

  test('property JSON round-trip keeps photos, defaults to empty', () {
    final withPhotos = sampleProperty(photos: [tinyPng, tinyPng]);
    final restored = Property.fromJson(withPhotos.toJson());
    expect(restored.photos, [tinyPng, tinyPng]);

    final withoutPhotos = sampleProperty();
    expect(withoutPhotos.photos, isEmpty);
    expect(Property.fromJson(withoutPhotos.toJson()).photos, isEmpty);
  });

  test('legacy property JSON without photos loads with empty list', () {
    final legacy = sampleProperty().toJson()..remove('photos');
    final restored = Property.fromJson(legacy);
    expect(restored.photos, isEmpty);
    expect(restored.title, 'شقة في التجمع');
  });

  test('photo cap allows up to maxPropertyPhotos', () {
    expect(canAddPropertyPhoto(0), isTrue);
    expect(canAddPropertyPhoto(maxPropertyPhotos - 1), isTrue);
    expect(canAddPropertyPhoto(maxPropertyPhotos), isFalse);
    expect(canAddPropertyPhoto(maxPropertyPhotos + 1), isFalse);
  });

  test('photo total base64 size limit accepts under, rejects over', () {
    final existing = ['a' * 1000000, 'b' * 1000000];
    // Under the limit: 2,000,000 + 1,000,000 <= 3,500,000.
    expect(photoFitsStorageLimit(existing, 'c' * 1000000), isTrue);
    // Exactly at the limit still fits.
    expect(photoFitsStorageLimit(existing, 'c' * 1500000), isTrue);
    // Over the limit: 2,000,000 + 1,500,001 > 3,500,000.
    expect(photoFitsStorageLimit(existing, 'c' * 1500001), isFalse);
    // A single oversized photo is rejected even with none existing.
    expect(
        photoFitsStorageLimit(const [], 'c' * (maxTotalPhotoBase64Bytes + 1)),
        isFalse);
  });

  testWidgets('property card shows photo thumbnail and opens viewer',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.addProperty(sampleProperty(photos: [tinyPng, tinyPng]));
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: PropertiesScreen(state: state),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // count badge
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(Image));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Edit form shows the photo strip with the current count.
    await tester.tap(find.text('شقة في التجمع'));
    await tester.pumpAndSettle();
    expect(find.text('صور العقار (اختياري)'), findsOneWidget);
    expect(find.text('2 / $maxPropertyPhotos'), findsOneWidget);
    expect(find.text('ضيف صورة'), findsOneWidget);
  });

  testWidgets('photo cap shows Arabic message instead of picking',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.addProperty(
        sampleProperty(photos: List.filled(maxPropertyPhotos, tinyPng)));
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: PropertiesScreen(state: state),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('شقة في التجمع'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('ضيف صورة'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ضيف صورة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('وصلت للحد الأقصى: $maxPropertyPhotos صور لكل عقار.'),
        findsOneWidget);
  });
}
