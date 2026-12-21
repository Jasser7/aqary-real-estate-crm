![Aqary Real Estate CRM](docs/banner.svg)

# عقاري — Aqary Real Estate CRM

> **▶️ جرّب التطبيق مباشرة في المتصفح:** https://jasser7.github.io/aqary-real-estate-crm/


An Arabic-first (RTL) real-estate CRM for brokers in Egypt: manage buyer/seller clients and their pipeline stage, track properties with price-per-meter, schedule follow-ups and viewings linked to clients and properties, record closed deals with commission tracking, and see pipeline stats at a glance — all offline with local persistence.

## ✨ المميزات

- **إدارة عملاء كاملة**: مشتري/بائع، رقم موبايل، ميزانية بالجنيه، اهتمام، ومرحلة في خط المبيعات (جديد ← تواصل ← معاينة ← تفاوض ← تم الإغلاق) — إضافة وتعديل وحذف.
- **إدارة عقارات**: شقة/فيلا/أرض/محل/دوبلكس، مساحة وسعر وموقع وحالة (متاح/محجوز/مباع)، مع حساب **سعر المتر** تلقائيًا.
- **متابعات ومعاينات** بتواريخ استحقاق، وتنبيه بصري للمتأخر منها، ومرتبطة بالعميل والعقار بالـ id — تعديل اسم العميل بيظهر في مهامه على طول من غير ما الرابط يتكسر.
- **صفقات وعمولات**: تسجيل الصفقة بقيمتها ونسبة العمولة، مع حساب مبلغ العمولة تلقائيًا وربطها بالعميل والعقار بالـ id.
- **لوحة إحصائيات**: العملاء حسب المرحلة، العقارات حسب الحالة، قيمة العقارات المتاحة، ميزانيات المشترين النشطين، وإجمالي العمولات وعدد الصفقات.
- **بحث وفلترة** في العملاء والعقارات بالاسم والمنطقة والنوع والمرحلة.
- **إعداد أول تشغيل**: شاشات مثال قصيرة موسومة «مثال للتوضيح» بتوريك شكل التطبيق وأرقامه، وبعدها نموذج إعداد (اسم المكتب أو الوسيط، المدينة أو منطقة العمل، رقم موبايل اختياري) — وبعدين التطبيق بيبدأ **من الصفر** ببياناتك انت بس، من غير أي بيانات جاهزة. بيانات المثال للعرض فقط ومش بتتسجل أبدًا، وتقدر تعدّل بيانات مكتبك بعد كده من الإعدادات.
- **واجهة عربية كاملة RTL** بتصميم Material 3، مع **وضع ليلي** بيتحفظ على الجهاز.
- **حفظ محلي** بـ `shared_preferences` (JSON) — البيانات بتفضل موجودة بعد قفل التطبيق، والتطبيق بيشتغل أوفلاين بالكامل من غير أي صور خارجية.

## 📸 صور من التطبيق

> معاينة للتصميم (design previews) — رسومات توضيحية لشكل الشاشات، مش لقطات من تشغيل فعلي.

| الشاشة الرئيسية | شاشة ثانية |
|---|---|
| ![معاينة ١](docs/preview-1.svg) | ![معاينة ٢](docs/preview-2.svg) |

## 🛠 التقنيات المستخدمة

- **Flutter** + **Dart** (Material 3)
- **shared_preferences** للحفظ المحلي بصيغة JSON
- إدارة حالة بـ `ChangeNotifier` من غير مكتبات خارجية إضافية
- أيقونات Material فقط، من غير صور خارجية

## ▶️ التشغيل

```bash
flutter pub get
flutter run
```

لتشغيل الاختبارات:

```bash
flutter test
```

> لو مجلدات المنصات (`android/` و`ios/`) مش موجودة في نسختك، ولّدها مرة واحدة
> بـ `flutter create .` — الأمر ده بيضيف ملفات المنصات من غير ما يمس كود `lib/`.

## 📁 هيكل المشروع

```
lib/
  main.dart
  models/models.dart      # BrokerProfile, Client, Property, FollowTask, Deal + stats helpers
  state/app_state.dart    # ChangeNotifier + shared_preferences JSON
  screens/                # setup (example + profile form), dashboard, clients, properties, tasks, deals
  widgets/common.dart
  theme/app_theme.dart    # navy / gold
test/logic_test.dart
```

## ملاحظة عن بناء الويب / Web build note

`web/index.html` و`web/manifest.json` هما **المصدر** اللي بيستخدمه `flutter build web`، واللي على `gh-pages` هو **ناتج البناء**.
أي تعديل يدوي في `web/` (عنوان، og tags، مَنيفست، صورة `web/og.jpg`) لازم يتبعه:

```bash
flutter build web --release --base-href /aqary-real-estate-crm/
```

ونشر الناتج على `gh-pages` — وإلا التعديل مش هيظهر على الموقع، أو يتمسح في أول بناء.

`web/index.html` and `web/manifest.json` are the **source**; `gh-pages` holds the **build output**. Any manual edit under `web/` must be followed by a rebuild and redeploy, or it will not reach the live site and will be lost on the next build.
