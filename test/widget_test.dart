import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_watch/main.dart';
import 'package:laundry_watch/models/laundry_machine.dart';
import 'package:laundry_watch/services/laundry_storage.dart';
import 'package:laundry_watch/widgets/machine_card.dart';
import 'package:laundry_watch/widgets/status_badge.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------- Helpers ----------

/// Starts the app with a tall screen so all 7+ cards are visible.
Future<void> startApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const LaundryWatchApp());
  await tester.pumpAndSettle();
}

/// Simulates closing and reopening the app: the whole widget tree is thrown
/// away, then a fresh LaundryWatchApp loads its data from SharedPreferences.
Future<void> restartApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
  await tester.pumpWidget(const LaundryWatchApp());
  await tester.pumpAndSettle();
}

/// Names of the cards currently shown, in display order.
List<String> visibleNames(WidgetTester tester) => tester
    .widgetList<MachineCard>(find.byType(MachineCard))
    .map((c) => c.machine.name)
    .toList();

Future<List<LaundryMachine>> storedMachines() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(LaundryStorage.storageKey);
  if (raw == null) return [];
  return (jsonDecode(raw) as List)
      .map((e) => LaundryMachine.fromJson(e as Map<String, dynamic>))
      .toList();
}

Future<void> openDetail(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

Finder starOf(String machineId) => find.descendant(
      of: find.byKey(ValueKey(machineId)),
      matching: find.byType(IconButton),
    );

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('searchField')), text);
  await tester.pumpAndSettle();
}

Future<void> chooseFilter(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(ChoiceChip, label));
  await tester.pumpAndSettle();
}

Future<void> chooseSort(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Sort'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> fillForm(
  WidgetTester tester, {
  String? name,
  String? mahallah,
  String? price,
}) async {
  if (name != null) {
    await tester.enterText(find.byKey(const Key('nameField')), name);
  }
  if (mahallah != null) {
    await tester.enterText(find.byKey(const Key('mahallahField')), mahallah);
  }
  if (price != null) {
    await tester.enterText(find.byKey(const Key('priceField')), price);
  }
}

Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.text('Save Machine'));
  await tester.pumpAndSettle();
}

String fieldText(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

// ---------- Tests ----------

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('A. Screens and navigation', () {
    testWidgets('Home opens with title, 7 machines and 4/7 free count',
        (tester) async {
      await startApp(tester);
      expect(find.text('Laundry Watch'), findsOneWidget);
      expect(find.byType(MachineCard), findsNWidgets(7));
      expect(find.text('4 of 7 Machines Free'), findsOneWidget);
      for (final f in ['All', 'Free', 'Busy', 'Favourite']) {
        expect(find.widgetWithText(ChoiceChip, f), findsOneWidget);
      }
    });

    testWidgets('Detail opens from a card and shows all fields',
        (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Dryer B2');
      expect(find.text('Machine Details'), findsOneWidget);
      expect(find.text('Dryer B2'), findsOneWidget);
      expect(find.text('Dryer'), findsOneWidget);
      expect(find.text('Busy'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text('RM 4.00'), findsOneWidget);
      expect(find.text('Mark as FREE'), findsOneWidget);
      expect(find.text('Delete Machine'), findsOneWidget);
    });

    testWidgets('Add form opens from the FAB', (tester) async {
      await startApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Add Machine'), findsWidgets);
      expect(fieldText(tester, 'nameField'), '');
    });

    testWidgets('Edit form opens pre-filled with existing values',
        (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Washer C1');
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Machine'), findsOneWidget);
      expect(fieldText(tester, 'nameField'), 'Washer C1');
      expect(fieldText(tester, 'mahallahField'), 'Mahallah Faruq - Block C');
      expect(fieldText(tester, 'priceField'), '3.50');
      expect(fieldText(tester, 'minutesField'), '40');
    });

    testWidgets('About opens with course, team and pinned machines',
        (tester) async {
      await startApp(tester);
      await tester.tap(find.byTooltip('About'));
      await tester.pumpAndSettle();
      expect(find.text('Version 1.0.0'), findsOneWidget);
      expect(find.textContaining('CSCI 4311'), findsOneWidget);
      expect(find.textContaining('2312409'), findsOneWidget);
      expect(find.textContaining('2315641'), findsOneWidget);
      expect(find.textContaining('2313409'), findsOneWidget);
      expect(find.textContaining('2313233'), findsOneWidget);
      expect(find.text('Pinned Machines (2)'), findsOneWidget);
      // The same MachineCard widget is reused here.
      expect(visibleNames(tester), ['Washer A1', 'Washer C1']);
    });
  });

  group('B. CRUD + E. persistence after restart', () {
    testWidgets('Create: add machine, it appears and survives restart',
        (tester) async {
      await startApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await fillForm(tester,
          name: 'Washer E5',
          mahallah: 'Mahallah Uthman - Block E',
          price: '5');
      await tapSave(tester);

      expect(find.text('Washer E5'), findsOneWidget);
      expect(find.text('5 of 8 Machines Free'), findsOneWidget);
      expect((await storedMachines()).length, 8);

      await restartApp(tester);
      expect(find.text('Washer E5'), findsOneWidget);
      expect(find.text('5 of 8 Machines Free'), findsOneWidget);
    });

    testWidgets('Create: busy machine with minutes is saved correctly',
        (tester) async {
      await startApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await fillForm(tester,
          name: 'Dryer E6', mahallah: 'Mahallah Uthman', price: '4.20');
      await tester.tap(find.text('Dryer'));
      await tester.tap(find.byKey(const Key('freeSwitch')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('minutesField')), '18');
      await tapSave(tester);

      final added = (await storedMachines()).last;
      expect(added.name, 'Dryer E6');
      expect(added.type, 'Dryer');
      expect(added.isFree, false);
      expect(added.minutesLeft, 18);
      expect(added.price, 4.2);
      expect(find.text('4 of 8 Machines Free'), findsOneWidget);
      expect(find.text('BUSY · 18 min'), findsOneWidget);
    });

    testWidgets('Update: edit keeps id/createdAt/favourite, survives restart',
        (tester) async {
      await startApp(tester);
      final before = (await LaundryStorage.loadMachines())
          .firstWhere((m) => m.name == 'Washer A1');

      await openDetail(tester, 'Washer A1');
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await fillForm(tester, name: 'Washer A1 Pro', price: '3.80');
      await tapSave(tester);

      // Detail screen shows the new values immediately.
      expect(find.text('Washer A1 Pro'), findsOneWidget);
      expect(find.text('RM 3.80'), findsOneWidget);
      await goBack(tester);
      expect(find.text('Washer A1 Pro'), findsOneWidget);
      expect(find.text('Washer A1'), findsNothing);

      await restartApp(tester);
      expect(find.text('Washer A1 Pro'), findsOneWidget);
      final after =
          (await storedMachines()).firstWhere((m) => m.id == before.id);
      expect(after.name, 'Washer A1 Pro');
      expect(after.price, 3.8);
      expect(after.createdAt, before.createdAt);
      expect(after.isFavourite, true);
      expect(find.byType(MachineCard), findsNWidgets(7));
    });

    testWidgets('Delete: confirm removes machine, survives restart',
        (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Dryer D2');
      await tester.tap(find.text('Delete Machine'));
      await tester.pumpAndSettle();
      expect(find.text('Delete machine?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Back on Home, machine gone, count updated (Dryer D2 was free).
      expect(find.text('Laundry Watch'), findsOneWidget);
      expect(find.text('Dryer D2'), findsNothing);
      expect(find.text('3 of 6 Machines Free'), findsOneWidget);

      await restartApp(tester);
      expect(find.text('Dryer D2'), findsNothing);
      expect(find.byType(MachineCard), findsNWidgets(6));
    });

    testWidgets('Delete: cancel keeps the machine', (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Dryer D2');
      await tester.tap(find.text('Delete Machine'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Machine Details'), findsOneWidget);
      await goBack(tester);
      expect(find.text('Dryer D2'), findsOneWidget);
      expect(find.byType(MachineCard), findsNWidgets(7));
    });

    testWidgets('Availability change survives restart', (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Washer A2');
      await tester.tap(find.text('Mark as BUSY'));
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(find.text('3 of 7 Machines Free'), findsOneWidget);

      await restartApp(tester);
      expect(find.text('3 of 7 Machines Free'), findsOneWidget);
    });

    testWidgets('Favourite change survives restart', (tester) async {
      await startApp(tester);
      await tester.tap(starOf('2')); // Dryer B2
      await tester.pumpAndSettle();
      await restartApp(tester);
      await chooseFilter(tester, 'Favourite');
      expect(visibleNames(tester), ['Dryer B2', 'Washer A1', 'Washer C1']);
    });
  });

  group('C. Validation', () {
    Future<void> openAddForm(WidgetTester tester) async {
      await startApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
    }

    testWidgets('Empty name, mahallah and price are rejected', (tester) async {
      await openAddForm(tester);
      await tapSave(tester);
      expect(find.text('Machine name cannot be empty'), findsOneWidget);
      expect(find.text('Mahallah cannot be empty'), findsOneWidget);
      expect(find.text('Enter a valid price, e.g. 3.00'), findsOneWidget);
      expect(find.byType(Form), findsOneWidget); // still on the form
      expect(await storedMachines(), isEmpty); // nothing saved
    });

    testWidgets('Whitespace-only name is rejected', (tester) async {
      await openAddForm(tester);
      await fillForm(tester, name: '   ', mahallah: 'Ali', price: '3');
      await tapSave(tester);
      expect(find.text('Machine name cannot be empty'), findsOneWidget);
    });

    testWidgets('Invalid and negative prices are rejected', (tester) async {
      await openAddForm(tester);
      await fillForm(tester, name: 'W', mahallah: 'Ali', price: 'abc');
      await tapSave(tester);
      expect(find.text('Enter a valid price, e.g. 3.00'), findsOneWidget);

      await fillForm(tester, price: '-2');
      await tapSave(tester);
      expect(find.text('Price cannot be negative'), findsOneWidget);
    });

    testWidgets('Negative and non-integer minutes are rejected',
        (tester) async {
      await openAddForm(tester);
      await fillForm(tester, name: 'W', mahallah: 'Ali', price: '3');
      await tester.tap(find.byKey(const Key('freeSwitch')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('minutesField')), '-5');
      await tapSave(tester);
      expect(find.text('Minutes cannot be negative'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('minutesField')), '2.5');
      await tapSave(tester);
      expect(find.text('Enter a whole number of minutes'), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
    });
  });

  group('D. Search and filter', () {
    testWidgets('Search by name', (tester) async {
      await startApp(tester);
      await search(tester, 'a1');
      expect(visibleNames(tester), ['Washer A1']);
    });

    testWidgets('Search by mahallah', (tester) async {
      await startApp(tester);
      await search(tester, 'siddiq');
      expect(visibleNames(tester), ['Dryer D2', 'Washer D1']);
    });

    testWidgets('Search by type', (tester) async {
      await startApp(tester);
      await search(tester, 'dryer');
      expect(visibleNames(tester), ['Dryer B2', 'Dryer C2', 'Dryer D2']);
    });

    testWidgets('No match shows empty message', (tester) async {
      await startApp(tester);
      await search(tester, 'zzz');
      expect(find.text('No machines found'), findsOneWidget);
    });

    testWidgets('Free, Busy, Favourite and All filters', (tester) async {
      await startApp(tester);
      await chooseFilter(tester, 'Free');
      expect(visibleNames(tester),
          ['Dryer C2', 'Dryer D2', 'Washer A1', 'Washer A2']);
      await chooseFilter(tester, 'Busy');
      expect(visibleNames(tester), ['Dryer B2', 'Washer C1', 'Washer D1']);
      await chooseFilter(tester, 'Favourite');
      expect(visibleNames(tester), ['Washer A1', 'Washer C1']);
      await chooseFilter(tester, 'All');
      expect(find.byType(MachineCard), findsNWidgets(7));
    });

    testWidgets('Search + filter combined (Free + "washer")', (tester) async {
      await startApp(tester);
      await chooseFilter(tester, 'Free');
      await search(tester, 'washer');
      expect(visibleNames(tester), ['Washer A1', 'Washer A2']);
      // Count still reflects ALL machines, not just the visible ones.
      expect(find.text('4 of 7 Machines Free'), findsOneWidget);
    });
  });

  group('F. Extensions', () {
    testWidgets('E1: star toggles favourite on and off', (tester) async {
      await startApp(tester);
      await tester.tap(starOf('1')); // Washer A1 was a favourite
      await tester.pumpAndSettle();
      await chooseFilter(tester, 'Favourite');
      expect(visibleNames(tester), ['Washer C1']);
      expect((await storedMachines()).firstWhere((m) => m.id == '1').isFavourite,
          false);

      await chooseFilter(tester, 'All');
      await tester.tap(starOf('1'));
      await tester.pumpAndSettle();
      await chooseFilter(tester, 'Favourite');
      expect(visibleNames(tester), ['Washer A1', 'Washer C1']);
    });

    testWidgets('E1: favourite from Detail shows in About pinned list',
        (tester) async {
      await startApp(tester);
      await openDetail(tester, 'Dryer C2');
      await tester.tap(find.byTooltip('Add to favourites'));
      await tester.pumpAndSettle();
      await goBack(tester);
      await tester.tap(find.byTooltip('About'));
      await tester.pumpAndSettle();
      expect(find.text('Pinned Machines (3)'), findsOneWidget);
      expect(visibleNames(tester), ['Washer A1', 'Washer C1', 'Dryer C2']);
    });

    testWidgets('E2: sort by name (default) and by newest', (tester) async {
      await startApp(tester);
      expect(visibleNames(tester), [
        'Dryer B2', 'Dryer C2', 'Dryer D2',
        'Washer A1', 'Washer A2', 'Washer C1', 'Washer D1',
      ]);
      await chooseSort(tester, 'Sort by Newest');
      expect(visibleNames(tester), [
        'Dryer D2', 'Washer D1', 'Dryer C2', 'Washer C1',
        'Washer A2', 'Dryer B2', 'Washer A1',
      ]);
      await chooseSort(tester, 'Sort by Name (A–Z)');
      expect(visibleNames(tester).first, 'Dryer B2');
    });

    testWidgets('E2: newest sort puts a newly added machine first and '
        'works with filters', (tester) async {
      await startApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await fillForm(tester, name: 'Aaa New', mahallah: 'Ali', price: '1');
      await tapSave(tester);
      await chooseSort(tester, 'Sort by Newest');
      await chooseFilter(tester, 'Free');
      expect(visibleNames(tester),
          ['Aaa New', 'Dryer D2', 'Dryer C2', 'Washer A2', 'Washer A1']);
    });

    testWidgets('E8: FREE / BUSY badges match each machine', (tester) async {
      await startApp(tester);
      expect(find.byType(StatusBadge), findsNWidgets(7));
      expect(find.text('FREE'), findsNWidgets(4));
      expect(find.text('BUSY · 25 min'), findsOneWidget);
      expect(find.text('BUSY · 40 min'), findsOneWidget);
      expect(find.text('BUSY · 15 min'), findsOneWidget);
    });
  });

  group('H. Layout', () {
    testWidgets('All four screens render on a small phone without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(720, 1380); // 360x690 logical
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const LaundryWatchApp());
      await tester.pumpAndSettle();
      expect(find.text('4 of 7 Machines Free'), findsOneWidget);

      await tester.tap(find.text('Dryer B2'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      await goBack(tester);
      await goBack(tester);
      await tester.tap(find.byTooltip('About'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('G. Free machine count', () {
    testWidgets('BUSY -> FREE increases, FREE -> BUSY decreases',
        (tester) async {
      await startApp(tester);
      expect(find.text('4 of 7 Machines Free'), findsOneWidget);

      await openDetail(tester, 'Dryer B2');
      await tester.tap(find.text('Mark as FREE'));
      await tester.pumpAndSettle();
      expect(find.text('FREE'), findsOneWidget); // badge on detail updated
      await goBack(tester);
      expect(find.text('5 of 7 Machines Free'), findsOneWidget);
      expect(find.text('FREE'), findsNWidgets(5));

      await openDetail(tester, 'Dryer C2');
      await tester.tap(find.text('Mark as BUSY'));
      await tester.pumpAndSettle();
      await goBack(tester);
      await openDetail(tester, 'Washer A1');
      await tester.tap(find.text('Mark as BUSY'));
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(find.text('3 of 7 Machines Free'), findsOneWidget);
    });
  });
}
