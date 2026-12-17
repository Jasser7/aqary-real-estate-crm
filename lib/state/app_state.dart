import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class AppState extends ChangeNotifier {
  /// Null until the first-run setup is completed.
  BrokerProfile? profile;
  List<Client> clients = [];
  List<Property> properties = [];
  List<FollowTask> tasks = [];
  List<Deal> deals = [];
  bool darkMode = false;
  bool loaded = false;

  static const _key = 'aqary_data_v1';

  /// True when the first-run setup screen should be shown.
  bool get needsSetup => profile == null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      // Fresh install: start from zero. No seed/demo data — the setup
      // screen collects the broker profile, then everything is empty.
      profile = null;
      clients = [];
      properties = [];
      tasks = [];
      deals = [];
    } else {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      // Data stored before profiles existed has no 'profile' key: keep
      // every record, just show the setup screen once.
      final profileJson = map['profile'] as Map<String, dynamic>?;
      profile =
          profileJson == null ? null : BrokerProfile.fromJson(profileJson);
      clients = (map['clients'] as List)
          .map((e) => Client.fromJson(e as Map<String, dynamic>))
          .toList();
      properties = (map['properties'] as List)
          .map((e) => Property.fromJson(e as Map<String, dynamic>))
          .toList();
      tasks = (map['tasks'] as List)
          .map((e) => FollowTask.fromJson(e as Map<String, dynamic>))
          .toList();
      // Data stored before deals existed has no 'deals' key.
      deals = ((map['deals'] as List?) ?? [])
          .map((e) => Deal.fromJson(e as Map<String, dynamic>))
          .toList();
      darkMode = map['darkMode'] as bool? ?? false;
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'profile': profile?.toJson(),
        'clients': clients.map((e) => e.toJson()).toList(),
        'properties': properties.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'deals': deals.map((e) => e.toJson()).toList(),
        'darkMode': darkMode,
      }),
    );
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  /// Saves (or updates) the broker profile from setup/settings.
  void saveProfile(BrokerProfile value) {
    profile = BrokerProfile(
      name: value.name.trim(),
      city: value.city.trim(),
      phone: value.phone.trim(),
    );
    _changed();
  }

  void toggleDark(bool value) {
    darkMode = value;
    _changed();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  void addClient(Client c) {
    clients.insert(
        0,
        Client(
            id: _newId(),
            name: c.name,
            phone: c.phone,
            type: c.type,
            budget: c.budget,
            interest: c.interest,
            stage: c.stage,
            notes: c.notes));
    _changed();
  }

  void updateClient(Client c) {
    final i = clients.indexWhere((e) => e.id == c.id);
    if (i >= 0) clients[i] = c;
    _changed();
  }

  int dealCountForClient(String id) =>
      deals.where((d) => d.clientId == id).length;

  bool hasDealsForClient(String id) => dealCountForClient(id) > 0;

  /// Deletes a client unless deals still reference it. Returns whether the
  /// client was deleted, so orphan deals can never keep counting toward
  /// total commission after their client disappears.
  bool deleteClient(String id) {
    if (hasDealsForClient(id)) return false;
    final before = clients.length;
    clients.removeWhere((e) => e.id == id);
    if (clients.length == before) return false;
    _changed();
    return true;
  }

  void addProperty(Property p) {
    properties.insert(
        0,
        Property(
            id: _newId(),
            title: p.title,
            type: p.type,
            area: p.area,
            price: p.price,
            location: p.location,
            status: p.status,
            rooms: p.rooms,
            photos: p.photos));
    _changed();
  }

  void updateProperty(Property p) {
    final i = properties.indexWhere((e) => e.id == p.id);
    if (i >= 0) properties[i] = p;
    _changed();
  }

  int dealCountForProperty(String id) =>
      deals.where((d) => d.propertyId == id).length;

  bool hasDealsForProperty(String id) => dealCountForProperty(id) > 0;

  /// Deletes a property unless deals still reference it. Returns whether
  /// the property was deleted.
  bool deleteProperty(String id) {
    if (hasDealsForProperty(id)) return false;
    final before = properties.length;
    properties.removeWhere((e) => e.id == id);
    if (properties.length == before) return false;
    _changed();
    return true;
  }

  void addTask(FollowTask t) {
    tasks.insert(
        0,
        FollowTask(
            id: _newId(),
            title: t.title,
            clientId: t.clientId,
            propertyId: t.propertyId,
            clientName: t.clientName,
            kind: t.kind,
            due: t.due));
    _changed();
  }

  void toggleTask(FollowTask t, bool done) {
    t.done = done;
    _changed();
  }

  void deleteTask(String id) {
    tasks.removeWhere((e) => e.id == id);
    _changed();
  }

  void addDeal(Deal d) {
    deals.insert(
        0,
        Deal(
            id: _newId(),
            clientId: d.clientId,
            propertyId: d.propertyId,
            value: d.value,
            commissionRate: d.commissionRate,
            date: d.date));
    // A recorded deal closes the loop: the property is sold and the
    // client reaches the final pipeline stage, without manual edits.
    propertyById(d.propertyId)?.status = 'مباع';
    clientById(d.clientId)?.stage = 'تم الإغلاق';
    _changed();
  }

  void deleteDeal(String id) {
    deals.removeWhere((e) => e.id == id);
    _changed();
  }

  // ---- Id lookups / display names ----
  Client? clientById(String? id) {
    if (id == null) return null;
    for (final c in clients) {
      if (c.id == id) return c;
    }
    return null;
  }

  Property? propertyById(String? id) {
    if (id == null) return null;
    for (final p in properties) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Live client name for a task; falls back to the legacy stored name when
  /// the task has no client id or the client was deleted.
  String taskClientName(FollowTask t) =>
      clientById(t.clientId)?.name ?? t.clientName;

  String? taskPropertyTitle(FollowTask t) => propertyById(t.propertyId)?.title;

  // ---- Computed pipeline stats ----
  Map<String, int> get leadsByStage =>
      countBy(clients, clientStages, (c) => c.stage);

  Map<String, int> get propertiesByStatus =>
      countBy(properties, propertyStatuses, (p) => p.status);

  double get availableValue => properties
      .where((p) => p.status == 'متاح')
      .fold(0.0, (sum, p) => sum + p.price);

  double get buyerBudgets => clients
      .where((c) => c.type == 'مشتري' && c.stage != 'تم الإغلاق')
      .fold(0.0, (sum, c) => sum + c.budget);

  double get totalCommission =>
      deals.fold(0.0, (sum, d) => sum + d.commissionAmount);

  List<FollowTask> get overdueTasks =>
      tasks.where((t) => t.isOverdue(DateTime.now())).toList();

  List<FollowTask> get todayTasks =>
      tasks.where((t) => !t.done && t.isDueToday(DateTime.now())).toList();
}
