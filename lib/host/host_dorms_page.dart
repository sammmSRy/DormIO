import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../maps/location_picker_page.dart';
import '../repositories/repositories.dart';

class HostDormsPage extends StatefulWidget {
  const HostDormsPage({super.key});

  @override
  State<HostDormsPage> createState() => _HostDormsPageState();
}

class _HostDormsPageState extends State<HostDormsPage> {
  final _repo = DormitoryRepository();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openForm([Dormitory? existing]) async {
    final uid = _uid;
    if (uid == null) return;

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _DormFormPage(ownerId: uid, existing: existing),
      ),
    );

    if (saved == true) {
      _showSnack(
        existing == null ? 'Dorm listing published!' : 'Listing updated!',
      );
    }
  }

  Future<void> _toggleActive(Dormitory dorm, bool active) async {
    try {
      await _repo.setActive(dorm.id, active);
    } on FirebaseException catch (e) {
      _showSnack('Could not update status: ${e.message ?? e.code}');
    }
  }

  Future<void> _updatePin(Dormitory dorm) async {
    final initial = dorm.hasLocation
        ? LatLng(dorm.latitude!, dorm.longitude!)
        : null;

    final picked = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(initial: initial),
      ),
    );

    if (picked == null) return;

    try {
      await _repo.updateDormitory(dorm.id, {
        'latitude': picked.latitude,
        'longitude': picked.longitude,
      });
      _showSnack('Map location updated for ${dorm.name}');
    } on FirebaseException catch (e) {
      _showSnack('Could not save coordinates: ${e.message ?? e.code}');
    }
  }

  Future<void> _confirmDelete(Dormitory dorm) async {
    if (dorm.residentIds.isNotEmpty) {
      _showSnack(
        'Cannot delete a dorm with active residents (${dorm.residentIds.length}). Hide it instead.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text(
          'Permanently remove "${dorm.name}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _repo.deleteDormitory(dorm.id);
      _showSnack('Deleted "${dorm.name}"');
    } on FirebaseException catch (e) {
      _showSnack('Could not delete listing: ${e.message ?? e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in as a host to manage listings.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Post a Dorm'),
      ),
      body: StreamBuilder<List<Dormitory>>(
        stream: _repo.watchByOwner(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final err = snapshot.error;
            final isMissingIndex = err is FirebaseException &&
                err.code == 'failed-precondition';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  isMissingIndex
                      ? 'Missing Firestore index for host listings (ownerId + createdAt).\nRun: firebase deploy --only firestore:indexes'
                      : 'Could not load listings:\n$err',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final dorms = snapshot.data ?? [];
          if (dorms.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.apartment_outlined,
                      size: 52,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No dorm listings yet',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Post your first dorm or condo so students can find and reserve a slot.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Post a Dorm'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: dorms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final dorm = dorms[index];
              return _HostDormCard(
                dorm: dorm,
                onToggleActive: (val) => _toggleActive(dorm, val),
                onEdit: () => _openForm(dorm),
                onPinMap: () => _updatePin(dorm),
                onDelete: () => _confirmDelete(dorm),
              );
            },
          );
        },
      ),
    );
  }
}

class _HostDormCard extends StatelessWidget {
  const _HostDormCard({
    required this.dorm,
    required this.onToggleActive,
    required this.onEdit,
    required this.onPinMap,
    required this.onDelete,
  });

  final Dormitory dorm;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onPinMap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: dorm.isActive
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${PropertyType.label(dorm.propertyType)} · ${PropertyType.label(dorm.roomType)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  dorm.isActive ? 'Active' : 'Hidden',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: dorm.isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: dorm.isActive,
                  onChanged: onToggleActive,
                ),
              ],
            ),
            Text(
              dorm.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${dorm.address}, ${dorm.city}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                  '₱${dorm.pricePerMonth.toStringAsFixed(0)}/mo',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  '${dorm.availableSlots}/${dorm.capacity} slots free',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  '${dorm.residentIds.length} resident(s)',
                  style: theme.textTheme.bodySmall,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      dorm.hasLocation
                          ? Icons.location_on
                          : Icons.location_off_outlined,
                      size: 15,
                      color: dorm.hasLocation
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      dorm.hasLocation ? 'Pinned on map' : 'No map pin',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: dorm.hasLocation
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onPinMap,
                  icon: const Icon(Icons.pin_drop_outlined, size: 18),
                  label: Text(dorm.hasLocation ? 'Move Pin' : 'Pin Map'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  tooltip: 'Delete listing',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DormFormPage extends StatefulWidget {
  const _DormFormPage({required this.ownerId, this.existing});

  final String ownerId;
  final Dormitory? existing;

  @override
  State<_DormFormPage> createState() => _DormFormPageState();
}

class _DormFormPageState extends State<_DormFormPage> {
  final _repo = DormitoryRepository();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _slotsCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _rulesCtrl;

  late String _propertyType;
  late String _roomType;
  late Set<String> _selectedAmenities;
  LatLng? _pickedLocation;
  bool _saving = false;

  static const List<String> _quickCities = [
    'Manila',
    'Quezon City',
    'Mandaluyong',
    'Makati',
  ];

  static const List<String> _amenityOptions = [
    'wifi',
    'aircon',
    'laundry',
    'kitchen',
    'study area',
    'cctv',
    'private bathroom',
    'gym',
    'pool',
    'elevator',
  ];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _cityCtrl = TextEditingController(text: e?.city ?? 'Manila');
    _priceCtrl = TextEditingController(
      text: e != null ? e.pricePerMonth.toStringAsFixed(0) : '',
    );
    _capacityCtrl = TextEditingController(
      text: e != null ? '${e.capacity}' : '4',
    );
    _slotsCtrl = TextEditingController(
      text: e != null ? '${e.availableSlots}' : '4',
    );
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _rulesCtrl = TextEditingController(text: e?.houseRules ?? '');

    _propertyType = e?.propertyType ?? PropertyType.dorm;
    _roomType = e?.roomType ?? RoomType.shared;
    _selectedAmenities = {...(e?.amenities ?? const <String>[])};
    if (e != null && e.hasLocation) {
      _pickedLocation = LatLng(e.latitude!, e.longitude!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _priceCtrl.dispose();
    _capacityCtrl.dispose();
    _slotsCtrl.dispose();
    _descCtrl.dispose();
    _rulesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final spot = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(initial: _pickedLocation),
      ),
    );
    if (spot != null && mounted) {
      setState(() => _pickedLocation = spot);
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final price = double.parse(_priceCtrl.text.replaceAll(',', '').trim());
    final capacity = int.parse(_capacityCtrl.text.trim());
    final slots = int.parse(_slotsCtrl.text.trim());

    final draft = Dormitory(
      id: widget.existing?.id ?? '',
      ownerId: widget.ownerId,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      roomType: _roomType,
      propertyType: _propertyType,
      pricePerMonth: price,
      capacity: capacity,
      availableSlots: slots,
      amenities: _selectedAmenities.toList(),
      houseRules: _rulesCtrl.text.trim(),
      isActive: widget.existing?.isActive ?? true,
      latitude: _pickedLocation?.latitude,
      longitude: _pickedLocation?.longitude,
      residentIds: widget.existing?.residentIds ?? const [],
    );

    final validationError = draft.validate();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await _repo.updateDormitory(widget.existing!.id, {
          'name': draft.name,
          'description': draft.description,
          'address': draft.address,
          'city': draft.city,
          'roomType': draft.roomType,
          'propertyType': draft.propertyType,
          'pricePerMonth': draft.pricePerMonth,
          'capacity': draft.capacity,
          'availableSlots': draft.availableSlots,
          'amenities': draft.amenities,
          'houseRules': draft.houseRules,
          'latitude': _pickedLocation == null ? FieldValue.delete() : draft.latitude,
          'longitude': _pickedLocation == null ? FieldValue.delete() : draft.longitude,
        });
      } else {
        await _repo.createDormitory(draft);
      }
      if (mounted) Navigator.pop(context, true);
    } on DbException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: ${e.message ?? e.code}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Listing' : 'Post a Dorm'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Dorm Name ----------
            TextFormField(
              controller: _nameCtrl,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.length < 3) return 'Enter at least 3 characters';
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Dorm / Property Name',
                hintText: 'e.g., Dapitan Student Residences',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ---------- Property Type ----------
            Text('Property Type', style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                for (final type in PropertyType.all)
                  ButtonSegment(
                    value: type,
                    label: Text(PropertyType.label(type)),
                  ),
              ],
              selected: {_propertyType},
              onSelectionChanged: (sel) =>
                  setState(() => _propertyType = sel.first),
            ),
            const SizedBox(height: 14),

            // ---------- Room Type ----------
            DropdownButtonFormField<String>(
              initialValue: _roomType,
              decoration: const InputDecoration(
                labelText: 'Room Type',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final r in RoomType.all)
                  DropdownMenuItem(
                    value: r,
                    child: Text(PropertyType.label(r)),
                  ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _roomType = val);
              },
            ),
            const SizedBox(height: 14),

            // ---------- Street Address ----------
            TextFormField(
              controller: _addressCtrl,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if ((v?.trim().length ?? 0) < 3) {
                  return 'Enter a valid street / barangay address';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Street Address',
                hintText: 'e.g., 1234 Dapitan St, Sampaloc',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),

            // ---------- City + Quick Chips ----------
            TextFormField(
              controller: _cityCtrl,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if ((v?.trim().length ?? 0) < 2) return 'City is required';
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                for (final city in _quickCities)
                  ActionChip(
                    label: Text(city),
                    onPressed: () => setState(() => _cityCtrl.text = city),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // ---------- Price, Capacity & Available Slots ----------
            TextFormField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: Validators.price,
              decoration: const InputDecoration(
                labelText: 'Monthly Rent per Person (₱)',
                prefixText: '₱ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _capacityCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        Validators.positiveInt(v, max: 50, field: 'Capacity'),
                    decoration: const InputDecoration(
                      labelText: 'Total Capacity',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _slotsCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final slots = int.tryParse((v ?? '').trim());
                      final cap = int.tryParse(_capacityCtrl.text.trim()) ?? 50;
                      if (slots == null || slots < 0) {
                        return 'Enter 0 or more';
                      }
                      if (slots > cap) {
                        return 'Max $cap';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Available Slots',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---------- Map Pin Picker ----------
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.location_on,
                  color: _pickedLocation != null
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                title: Text(
                  _pickedLocation != null
                      ? 'Pinned (${_pickedLocation!.latitude.toStringAsFixed(4)}, ${_pickedLocation!.longitude.toStringAsFixed(4)})'
                      : 'Pin Dorm Location on Map',
                ),
                subtitle: const Text(
                  'Optional · Lets seekers see your listing on the map',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_pickedLocation != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Remove pin',
                        onPressed: () => setState(() => _pickedLocation = null),
                      ),
                    FilledButton.tonal(
                      onPressed: _pickOnMap,
                      child: Text(_pickedLocation != null ? 'Change' : 'Pick'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Amenities ----------
            Text('Amenities', style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final item in _amenityOptions)
                  FilterChip(
                    label: Text(item),
                    selected: _selectedAmenities.contains(item),
                    onSelected: (checked) {
                      setState(() {
                        if (checked) {
                          _selectedAmenities.add(item);
                        } else {
                          _selectedAmenities.remove(item);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // ---------- Description & House Rules ----------
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Near UST Gate 2, includes water & high-speed Wi-Fi…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rulesCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'House Rules (optional)',
                hintText: 'Curfew at 11 PM, no overnight guests, clean as you go…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                _saving
                    ? 'Saving…'
                    : (_isEditing ? 'Save Changes' : 'Publish Listing'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}