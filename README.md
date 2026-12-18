# Laundry Watch — CSCI 4311 Group Project

Section 2 · Group Kebilalan · Topic 15 — Laundry Watch

## Members

1. Muhammad Dinie Haiqal Bin Hamzah (2312409) — built: data model, dummy data, storage service, Home screen, search, Free/Busy filter, free machine count
2. Muhammad Faiz Nabil Bin Faizan (2315641) — built: Add/Edit form, form validation, delete confirmation dialog, reusable MachineCard, E1 Favourite
3. Muhammad Danish Asyraaf Bin Mohd Parid (2313409) — built: Detail screen, Free/Busy toggle, status updates, E8 Status badge
4. Adam Muzzammil Bin Mohd Saiful Nizam (2313233) — built: About screen, Pinned Machines, E2 Sort menu, app theme, README

## How to run it

```bash
flutter pub get
flutter run
```

## Demo videos (unlisted — total ~15 min)

| Member | Demonstrates | Link |
|---|---|---|
| Adam | list, detail, navigation | <https://youtu.be/6DV0RAugO-o?is=Zby_LNxKVvKhpLOw> |
| Faiz | add form + validation | <https://youtu.be/6DV0RAugO-o?is=Zby_LNxKVvKhpLOw> |
| Danish | edit + delete with confirm | <https://youtu.be/6DV0RAugO-o?is=Zby_LNxKVvKhpLOw> |
| Dinie | search/filter + twist (Free/Busy filter, free machine count) + restart | <https://youtu.be/6DV0RAugO-o?is=Zby_LNxKVvKhpLOw> |

## Features checklist

Core spec:
- [x] 1. Four screens — list, detail, add/edit form, About
- [x] 2. One model class with 5+ fields
- [x] 3. Full CRUD — add, read, edit, delete with confirm dialog
- [x] 4. Data survives a restart (shared_preferences)
- [x] 5. Search / filter on the list
- [x] 6. Form validation — at least 2 rules
- [x] 7. One custom widget reused in 2 places

Extensions (required: members - 1):
- [x] E1 Favourite / Pin items
- [x] E2 Sort menu
- [x] E8 Status badge

## Contribution table

| Member | Built |
|---|---|
| Dinie | Home screen, data model, dummy data, storage service, search, Free/Busy filter, free machine count (`models/laundry_machine.dart`, `data/dummy_machines.dart`, `services/laundry_storage.dart`, `screens/home_screen.dart`) |
| Faiz | Add/Edit form, form validation, delete confirmation, MachineCard, E1 Favourite (`screens/machine_form_screen.dart`, `widgets/machine_card.dart`, delete dialog in `screens/detail_screen.dart`) |
| Danish | Detail screen, Free/Busy toggle, status updates, E8 Status badge (`screens/detail_screen.dart`, `widgets/status_badge.dart`) |
| Adam | About screen, Pinned Machines, E2 Sort menu, theme, README (`screens/about_screen.dart`, sort menu in `screens/home_screen.dart`, `main.dart`, `README.md`) |"# laundry_watch" 
