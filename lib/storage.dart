import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'achievements.dart';
import 'models.dart';

Future<List<Alarm>> loadAlarms() async {
  final prefs = await SharedPreferences.getInstance();
  final s = prefs.getString('alarms');
  if (s == null) return [];
  final list = jsonDecode(s) as List;
  return list.map((e) => Alarm.fromJson(e)).toList();
}

Future<void> saveAlarms(List<Alarm> alarms) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      'alarms', jsonEncode(alarms.map((a) => a.toJson()).toList()));
}

Future<Tracker> loadTracker() async {
  final prefs = await SharedPreferences.getInstance();
  final s = prefs.getString('tracker');
  if (s == null) return Tracker();
  return Tracker.fromJson(jsonDecode(s));
}

Future<void> saveTracker(Tracker t) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('tracker', jsonEncode(t.toJson()));
}
