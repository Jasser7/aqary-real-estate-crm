import '../models/models.dart';

List<Client> seedClients() => [
      Client(
          id: 'c1',
          name: 'أحمد محمود الشاذلي',
          phone: '01001234567',
          type: 'مشتري',
          budget: 4500000,
          interest: 'شقة 3 غرف في التجمع الخامس',
          stage: 'معاينة'),
      Client(
          id: 'c2',
          name: 'سارة عبد الرحمن',
          phone: '01119876543',
          type: 'مشتري',
          budget: 2800000,
          interest: 'شقة قريبة من مترو مدينة نصر',
          stage: 'تواصل'),
      Client(
          id: 'c3',
          name: 'الحاج محمد السيد',
          phone: '01223334455',
          type: 'بائع',
          budget: 12000000,
          interest: 'بيع فيلا في الشيخ زايد',
          stage: 'تفاوض'),
      Client(
          id: 'c4',
          name: 'كريم وليد حسن',
          phone: '01555667788',
          type: 'مشتري',
          budget: 6500000,
          interest: 'دوبلكس في المعادي',
          stage: 'جديد'),
      Client(
          id: 'c5',
          name: 'منى خالد إبراهيم',
          phone: '01099887766',
          type: 'بائع',
          budget: 3900000,
          interest: 'بيع شقة في مصر الجديدة',
          stage: 'تم الإغلاق'),
      Client(
          id: 'c6',
          name: 'يوسف طارق عادل',
          phone: '01144556677',
          type: 'مشتري',
          budget: 1800000,
          interest: 'أرض في مدينة بدر للاستثمار',
          stage: 'معاينة'),
    ];

List<Property> seedProperties() => [
      Property(
          id: 'p1',
          title: 'شقة ١٦٥م بإطلالة مفتوحة',
          type: 'شقة',
          area: 165,
          price: 4950000,
          location: 'التجمع الخامس، القاهرة الجديدة',
          status: 'متاح',
          rooms: 3),
      Property(
          id: 'p2',
          title: 'فيلا مستقلة بحمام سباحة',
          type: 'فيلا',
          area: 420,
          price: 18500000,
          location: 'الشيخ زايد، الجيزة',
          status: 'متاح',
          rooms: 5),
      Property(
          id: 'p3',
          title: 'شقة ١٢٠م قرب المترو',
          type: 'شقة',
          area: 120,
          price: 2640000,
          location: 'مدينة نصر، القاهرة',
          status: 'محجوز',
          rooms: 2),
      Property(
          id: 'p4',
          title: 'قطعة أرض ٥٠٠م على شارع رئيسي',
          type: 'أرض',
          area: 500,
          price: 3000000,
          location: 'مدينة بدر، القاهرة',
          status: 'متاح',
          rooms: 0),
      Property(
          id: 'p5',
          title: 'دوبلكس بحديقة خاصة',
          type: 'دوبلكس',
          area: 260,
          price: 7800000,
          location: 'المعادي، القاهرة',
          status: 'متاح',
          rooms: 4),
      Property(
          id: 'p6',
          title: 'محل تجاري ٨٠م',
          type: 'محل',
          area: 80,
          price: 5600000,
          location: 'مصر الجديدة، القاهرة',
          status: 'مباع',
          rooms: 0),
    ];

List<FollowTask> seedTasks() {
  final now = DateTime.now();
  DateTime inDays(int d) => DateTime(now.year, now.month, now.day + d, 12);
  return [
    FollowTask(
        id: 't1',
        title: 'معاينة شقة التجمع الخامس',
        clientId: 'c1',
        propertyId: 'p1',
        clientName: 'أحمد محمود الشاذلي',
        kind: 'معاينة',
        due: inDays(0)),
    FollowTask(
        id: 't2',
        title: 'مكالمة متابعة بخصوص الميزانية',
        clientId: 'c2',
        clientName: 'سارة عبد الرحمن',
        kind: 'متابعة',
        due: inDays(1)),
    FollowTask(
        id: 't3',
        title: 'إرسال صور فيلا الشيخ زايد',
        clientId: 'c3',
        propertyId: 'p2',
        clientName: 'الحاج محمد السيد',
        kind: 'متابعة',
        due: inDays(-1)),
    FollowTask(
        id: 't4',
        title: 'معاينة أرض مدينة بدر',
        clientId: 'c6',
        propertyId: 'p4',
        clientName: 'يوسف طارق عادل',
        kind: 'معاينة',
        due: inDays(3)),
  ];
}

List<Deal> seedDeals() {
  final now = DateTime.now();
  DateTime inDays(int d) => DateTime(now.year, now.month, now.day + d, 12);
  return [
    Deal(
        id: 'd1',
        clientId: 'c5', // منى خالد إبراهيم — تم الإغلاق
        propertyId: 'p6', // محل تجاري ٨٠م — مباع
        value: 5600000,
        commissionRate: 2.5,
        date: inDays(-12)),
    Deal(
        id: 'd2',
        clientId: 'c3', // الحاج محمد السيد
        propertyId: 'p2', // فيلا مستقلة بحمام سباحة
        value: 18000000,
        commissionRate: 2,
        date: inDays(-5)),
    Deal(
        id: 'd3',
        clientId: 'c6', // يوسف طارق عادل
        propertyId: 'p4', // قطعة أرض ٥٠٠م
        value: 2900000,
        commissionRate: 2.5,
        date: inDays(-2)),
  ];
}
