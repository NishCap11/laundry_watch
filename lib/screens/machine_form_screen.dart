// Owner: Faiz — Add / Edit machine form with validation.
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';

class MachineFormScreen extends StatefulWidget {
  final LaundryMachine? machine;

  const MachineFormScreen({super.key, this.machine});

  @override
  State<MachineFormScreen> createState() => _MachineFormScreenState();
}

class _MachineFormScreenState extends State<MachineFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _mahallahController;
  late TextEditingController _priceController;
  late TextEditingController _minsController;
  late String _type;
  late bool _isFree;

  bool get _isEditing => widget.machine != null;

  @override
  void initState() {
    super.initState();
    final m = widget.machine;
    _nameController = TextEditingController(text: m?.name ?? '');
    _mahallahController = TextEditingController(text: m?.mahallah ?? '');
    _priceController = TextEditingController(
      text: m != null ? m.price.toStringAsFixed(2) : '',
    );
    _minsController = TextEditingController(
      text: m != null ? m.minutesLeft.toString() : '0',
    );
    _type = m?.type ?? 'Washer';
    _isFree = m?.isFree ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mahallahController.dispose();
    _priceController.dispose();
    _minsController.dispose();
    super.dispose();
  }

  // ---------- Validators ----------

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName cannot be empty';
    }
    return null;
  }

  String? _validateMinutes(String? value) {
    final mins = int.tryParse(value?.trim() ?? '');
    if (mins == null) return 'Enter a whole number of minutes';
    if (mins < 0) return 'Minutes cannot be negative';
    return null;
  }

  String? _validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    if (price == null) return 'Enter a valid price, e.g. 3.00';
    if (price < 0) return 'Price cannot be negative';
    return null;
  }

  // ---------- Save ----------

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final mahallah = _mahallahController.text.trim();
    final price = double.parse(_priceController.text.trim());
    final minutes = _isFree ? 0 : int.parse(_minsController.text.trim());

    final LaundryMachine result;
    final existing = widget.machine;
    if (existing != null) {
      result = existing.copyWith(
        name: name,
        mahallah: mahallah,
        type: _type,
        isFree: _isFree,
        minutesLeft: minutes,
        price: price,
      );
    } else {
      final now = DateTime.now();
      result = LaundryMachine(
        id: now.microsecondsSinceEpoch.toString(),
        name: name,
        mahallah: mahallah,
        type: _type,
        isFree: _isFree,
        minutesLeft: minutes,
        price: price,
        createdAt: now,
      );
    }

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Machine' : 'Add Machine'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('nameField'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Machine Name *',
                hintText: 'e.g. Washer A1',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => _validateRequired(v, 'Machine name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('mahallahField'),
              controller: _mahallahController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Mahallah & Block *',
                hintText: 'e.g. Mahallah Ali - Block B',
                prefixIcon: Icon(Icons.apartment),
              ),
              validator: (v) => _validateRequired(v, 'Mahallah'),
            ),
            const SizedBox(height: 14),
            const Text('Machine Type'),
            const SizedBox(height: 6),
            Row(
              children: [
                ChoiceChip(
                  avatar: const Icon(Icons.local_laundry_service, size: 18),
                  label: const Text('Washer'),
                  selected: _type == 'Washer',
                  onSelected: (_) => setState(() => _type = 'Washer'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: const Icon(Icons.dry_cleaning, size: 18),
                  label: const Text('Dryer'),
                  selected: _type == 'Dryer',
                  onSelected: (_) => setState(() => _type = 'Dryer'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('priceField'),
              controller: _priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (RM) *',
                hintText: 'e.g. 3.00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: _validatePrice,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('freeSwitch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Machine is free now'),
              subtitle: Text(_isFree ? 'FREE' : 'BUSY'),
              value: _isFree,
              onChanged: (val) => setState(() => _isFree = val),
            ),
            if (!_isFree)
              TextFormField(
                key: const Key('minutesField'),
                controller: _minsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minutes Left *',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                validator: _validateMinutes,
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save Machine'),
            ),
          ],
        ),
      ),
    );
  }
}
