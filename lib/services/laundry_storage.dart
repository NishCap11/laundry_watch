// Owner: Dinie — saves and loads the machine list with shared_preferences.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/dummy_machines.dart';
import '../models/laundry_machine.dart';

class LaundryStorage {
  
  static const String storageKey = 'laundry_machines';


  static const String backupKey = 'laundry_machines_backup';

 
  static Future<List<LaundryMachine>> loadMachines() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(storageKey);

    if (jsonString == null) {
      return List.of(dummyMachines);
    }

    try {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((item) => LaundryMachine.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {

      await prefs.setString(backupKey, jsonString);
      return List.of(dummyMachines);
    }
  }

  
  static Future<void> saveMachines(List<LaundryMachine> machines) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString =
        jsonEncode(machines.map((m) => m.toJson()).toList());
    await prefs.setString(storageKey, jsonString);
  }
}
