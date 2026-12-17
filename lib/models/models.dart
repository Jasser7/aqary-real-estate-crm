/// Domain models for Aqary. Pure Dart (no Flutter imports) so they can be
/// unit-tested without pumping the app.

class Client {
  final String id;
  String name;
  String phone;
  String type; // مشتري | بائع
  double budget; // EGP
  String interest;
  String stage; // جديد | تواصل | معاينة | تفاوض | تم الإغلاق
  String notes;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    required this.budget,
    required this.interest,
    required this.stage,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'type': type,
        'budget': budget,
        'interest': interest,
        'stage': stage,
        'notes': notes,
      };

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String,
        type: j['type'] as String,
        budget: (j['budget'] as num).toDouble(),
        interest: j['interest'] as String,
        stage: j['stage'] as String,
        notes: (j['notes'] as String?) ?? '',
      );
}

class Property {
  final String id;
  String title;
  String type; // شقة | فيلا | أرض | محل | دوبلكس
  double area; // sqm
  double price; // EGP
  String location;
  String status; // متاح | محجوز | مباع
  int rooms;

  Property({
    required this.id,
    required this.title,
    required this.type,
    required this.area,
    required this.price,
    required this.location,
    required this.status,
    required this.rooms,
  });

  double get pricePerMeter => area <= 0 ? 0 : price / area;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'area': area,
        'price': price,
        'location': location,
        'status': status,
        'rooms': rooms,
      };

  factory Property.fromJson(Map<String, dynamic> j) => Property(
        id: j['id'] as String,
        title: j['title'] as String,
        type: j['type'] as String,
        area: (j['area'] as num).toDouble(),
        price: (j['price'] as num).toDouble(),
        location: j['location'] as String,
        status: j['status'] as String,
        rooms: (j['rooms'] as num).toInt(),
      );
}

class FollowTask {
  final String id;
  String title;

  /// Id of the linked client, when the task was created with the client
  /// dropdown. Null for tasks stored before id linking existed.
  String? clientId;

  /// Id of the linked property (e.g. the unit being viewed), if any.
  String? propertyId;

  /// Legacy free-text client name, kept as a display fallback for tasks
  /// stored before id linking (and as a snapshot if the client is deleted).
  /// When [clientId] resolves, the live client name wins, so renaming a
  /// client is reflected in tasks automatically.
  String clientName;
  String kind; // متابعة | معاينة
  DateTime due;
  bool done;

  FollowTask({
    required this.id,
    required this.title,
    this.clientId,
    this.propertyId,
    this.clientName = '',
    required this.kind,
    required this.due,
    this.done = false,
  });

  bool isOverdue(DateTime now) =>
      !done && due.isBefore(DateTime(now.year, now.month, now.day));

  bool isDueToday(DateTime now) =>
      due.year == now.year && due.month == now.month && due.day == now.day;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'clientId': clientId,
        'propertyId': propertyId,
        'clientName': clientName,
        'kind': kind,
        'due': due.toIso8601String(),
        'done': done,
      };

  factory FollowTask.fromJson(Map<String, dynamic> j) => FollowTask(
        id: j['id'] as String,
        title: j['title'] as String,
        // Old stored JSON has only clientName; ids stay null there.
        clientId: j['clientId'] as String?,
        propertyId: j['propertyId'] as String?,
        clientName: (j['clientName'] as String?) ?? '',
        kind: j['kind'] as String,
        due: DateTime.parse(j['due'] as String),
        done: j['done'] as bool? ?? false,
      );
}

/// A closed deal: which client bought/sold which property, for how much,
/// and the broker's commission rate on it.
class Deal {
  final String id;
  String clientId;
  String propertyId;
  double value; // EGP
  double commissionRate; // percent, e.g. 2.5 means 2.5%
  DateTime date;

  Deal({
    required this.id,
    required this.clientId,
    required this.propertyId,
    required this.value,
    required this.commissionRate,
    required this.date,
  });

  double get commissionAmount => value * commissionRate / 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'propertyId': propertyId,
        'value': value,
        'commissionRate': commissionRate,
        'date': date.toIso8601String(),
      };

  factory Deal.fromJson(Map<String, dynamic> j) => Deal(
        id: j['id'] as String,
        clientId: j['clientId'] as String,
        propertyId: j['propertyId'] as String,
        value: (j['value'] as num).toDouble(),
        commissionRate: (j['commissionRate'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
      );
}

const clientStages = ['جديد', 'تواصل', 'معاينة', 'تفاوض', 'تم الإغلاق'];
const propertyStatuses = ['متاح', 'محجوز', 'مباع'];
const propertyTypes = ['شقة', 'فيلا', 'أرض', 'محل', 'دوبلكس'];

/// Counts items by a string key, keeping every key in [keys] present.
Map<String, int> countBy<T>(
    List<T> items, List<String> keys, String Function(T) keyOf) {
  final result = {for (final k in keys) k: 0};
  for (final item in items) {
    final k = keyOf(item);
    result[k] = (result[k] ?? 0) + 1;
  }
  return result;
}

String formatMoney(double v) {
  final s = v.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
