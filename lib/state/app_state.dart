import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  List<Client> clients = [];
  List<Property> properties = [];
  List<FollowTask> tasks = [];
  bool darkMode = false;
  bool loaded = false;

  static const _key = 'aqary_data_v1';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      clients = seedClients();
      properties = seedProperties();
      tasks = seedTasks();
    } else {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      clients = (map['clients'] as List)
          .map((e) => Client.fromJson(e as Map<String, dynamic>))
          .toList();
      properties = (map['properties'] as List)
          .map((e) => Property.fromJson(e as Map<String, dynamic>))
          .toList();
      tasks = (map['tasks'] as List)
          .map((e) => FollowTask.fromJson(e as Map<String, dynamic>))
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
        'clients': clients.map((e) => e.toJson()).toList(),
        'properties': properties.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'darkMode': darkMode,
      }),
    );
  }

  void _changed() {
    notifyListeners();
    _save();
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

  void deleteClient(String id) {
    clients.removeWhere((e) => e.id == id);
    _changed();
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
            rooms: p.rooms));
    _changed();
  }

  void updateProperty(Property p) {
    final i = properties.indexWhere((e) => e.id == p.id);
    if (i >= 0) properties[i] = p;
    _changed();
  }

  void deleteProperty(String id) {
    properties.removeWhere((e) => e.id == id);
    _changed();
  }

  void addTask(FollowTask t) {
    tasks.insert(
        0,
        FollowTask(
            id: _newId(),
            title: t.title,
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

  List<FollowTask> get overdueTasks =>
      tasks.where((t) => t.isOverdue(DateTime.now())).toList();

  List<FollowTask> get todayTasks =>
      tasks.where((t) => !t.done && t.isDueToday(DateTime.now())).toList();
}
