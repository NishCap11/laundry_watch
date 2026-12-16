import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_watch/data/dummy_machines.dart';
import 'package:laundry_watch/models/laundry_machine.dart';
import 'package:laundry_watch/services/laundry_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final sample = LaundryMachine(
    id: 'x1',
    name: 'Washer Z9',
    mahallah: 'Mahallah Uthman - Block E',
    type: 'Washer',
    isFree: false,
    minutesLeft: 12,
    price: 3.5,
    isFavourite: true,
    createdAt: DateTime(2026, 11, 5, 14, 30),
  );

  group('LaundryMachine model', () {
    test('toJson / fromJson round trip keeps all 9 fields', () {
      final copy = LaundryMachine.fromJson(
        jsonDecode(jsonEncode(sample.toJson())) as Map<String, dynamic>,
      );
      expect(copy.id, sample.id);
      expect(copy.name, sample.name);
      expect(copy.mahallah, sample.mahallah);
      expect(copy.type, sample.type);
      expect(copy.isFree, sample.isFree);
      expect(copy.minutesLeft, sample.minutesLeft);
      expect(copy.price, sample.price);
      expect(copy.isFavourite, sample.isFavourite);
      expect(copy.createdAt, sample.createdAt);
    });

    test('fromJson accepts whole-number price (e.g. 3 instead of 3.0)', () {
      final json = sample.toJson()..['price'] = 3;
      expect(LaundryMachine.fromJson(json).price, 3.0);
    });

    test('copyWith keeps id and createdAt', () {
      final edited = sample.copyWith(name: 'New name', isFree: true);
      expect(edited.id, sample.id);
      expect(edited.createdAt, sample.createdAt);
      expect(edited.isFavourite, sample.isFavourite);
      expect(edited.name, 'New name');
      expect(edited.isFree, true);
    });
  });

  group('Dummy data', () {
    test('7 machines: 4 free, 3 busy, 2 favourites, unique ids', () {
      expect(dummyMachines.length, 7);
      expect(dummyMachines.where((m) => m.isFree).length, 4);
      expect(dummyMachines.where((m) => !m.isFree).length, 3);
      expect(dummyMachines.where((m) => m.isFavourite).length, 2);
      expect(dummyMachines.map((m) => m.id).toSet().length, 7);
    });
  });

  group('LaundryStorage', () {
    test('empty storage returns the 7 dummy machines', () async {
      SharedPreferences.setMockInitialValues({});
      final machines = await LaundryStorage.loadMachines();
      expect(machines.length, 7);
      expect(machines.first.name, 'Washer A1');
    });

    test('save then load returns the same list', () async {
      SharedPreferences.setMockInitialValues({});
      await LaundryStorage.saveMachines([sample]);
      final loaded = await LaundryStorage.loadMachines();
      expect(loaded.length, 1);
      expect(loaded.single.name, 'Washer Z9');
      expect(loaded.single.minutesLeft, 12);
    });

    test('saved empty list stays empty (not replaced by dummy data)',
        () async {
      SharedPreferences.setMockInitialValues({});
      await LaundryStorage.saveMachines([]);
      expect(await LaundryStorage.loadMachines(), isEmpty);
    });

    test('invalid stored data falls back to dummy data and is backed up',
        () async {
      SharedPreferences.setMockInitialValues(
          {LaundryStorage.storageKey: 'not valid json'});
      final machines = await LaundryStorage.loadMachines();
      expect(machines.length, 7);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LaundryStorage.backupKey), 'not valid json');
    });
  });
}
