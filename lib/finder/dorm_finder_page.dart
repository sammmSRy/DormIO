import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../maps/dorm_map_page.dart';
import '../models/dormitory.dart';
import '../repositories/dormitory_repository.dart';
import '../widgets/dormio_logo.dart';

class DormFinderPage extends StatefulWidget {
  const DormFinderPage({super.key, this.onSelectDorm});

  final ValueChanged<Dormitory>? onSelectDorm;

  @override
  State<DormFinderPage> createState() => _DormFinderPageState();
}

class _DormFinderPageState extends State<DormFinderPage> {
  static const List<String> _cities = [
    'Manila',
    'Quezon City',
    'Mandaluyong',
    'Makati',
  ];

  static const double _minBudget = 1500;
  static const double _noLimitValue = 10000;

  final _repo = DormitoryRepository();
  final _searchCtrl = TextEditingController();

  String? _selectedCity;
  double _sliderPrice = _noLimitValue;
  List<Dormitory> _dorms = [];
  bool _loading = true;
  String? _error;

  double? get _effectiveMaxPrice =>
      _sliderPrice >= _noLimitValue ? null : _sliderPrice;

  @override
  void initState() {
    super.initState();
    _fetchDorms();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchDorms() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _repo.search(
        city: _selectedCity,
        maxPrice: _effectiveMaxPrice,
        nameQuery: _searchCtrl.text,
        limit: 100,
      );
      if (!mounted) return;
      setState(() {
        _dorms = result.items;
        _loading = false;
      });
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == 'failed-precondition'
            ? 'Missing Firestore index for this filter combination.'
            : (e.message ?? e.code);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _openMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DormMapPage(
          city: _selectedCity,
          maxPrice: _effectiveMaxPrice,
        ),
      ),
    );
  }

  void _resetFilters() {
    _searchCtrl.clear();
    setState(() {
      _selectedCity = null;
      _sliderPrice = _noLimitValue;
    });
    _fetchDorms();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budgetLabel = _effectiveMaxPrice == null
        ? 'Any budget'
        : 'Up to ₱${_sliderPrice.toStringAsFixed(0)} / mo';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DormioLogo(size: 28, borderRadius: 7),
            SizedBox(width: 10),
            Text('Find a Dorm'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh listings',
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDorms,
          ),
          IconButton(
            tooltip: 'View on map',
            icon: const Icon(Icons.map_outlined),
            onPressed: _openMap,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dorm_finder_map_fab',
        onPressed: _openMap,
        icon: const Icon(Icons.map),
        label: Text(
          _dorms.isEmpty ? 'Map' : 'Map (${_dorms.length})',
        ),
      ),
      body: Column(
        children: [
          // ---------- Filter Panel ----------
          Material(
            color: theme.colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _fetchDorms(),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search dorm name or street…',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: _searchCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _fetchDorms();
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('All Cities'),
                            selected: _selectedCity == null,
                            onSelected: (_) {
                              setState(() => _selectedCity = null);
                              _fetchDorms();
                            },
                          ),
                        ),
                        for (final city in _cities)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(city),
                              selected: _selectedCity == city,
                              onSelected: (selected) {
                                setState(
                                  () => _selectedCity = selected ? city : null,
                                );
                                _fetchDorms();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Max Monthly Budget', style: theme.textTheme.labelLarge),
                      Text(
                        budgetLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _sliderPrice,
                    min: _minBudget,
                    max: _noLimitValue,
                    divisions: 17,
                    label: budgetLabel,
                    onChanged: (value) => setState(() => _sliderPrice = value),
                    onChangeEnd: (_) => _fetchDorms(),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          // ---------- Results List ----------
          Expanded(
            child: _buildBody(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _fetchDorms,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_dorms.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No dorms match your current filters.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _resetFilters,
                child: const Text('Reset filters'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchDorms,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: _dorms.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final dorm = _dorms[index];
          return _DormCard(
            dorm: dorm,
            onTap: widget.onSelectDorm == null
                ? null
                : () => widget.onSelectDorm!(dorm),
          );
        },
      ),
    );
  }
}

class _DormCard extends StatelessWidget {
  const _DormCard({required this.dorm, this.onTap});

  final Dormitory dorm;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCondo = dorm.propertyType == PropertyType.condo;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      color: isCondo
                          ? theme.colorScheme.secondaryContainer
                          : theme.colorScheme.primaryContainer,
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
                    '₱${dorm.pricePerMonth.toStringAsFixed(0)}/mo',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                dorm.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${dorm.address}, ${dorm.city}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.bed_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${dorm.availableSlots} of ${dorm.capacity} slots free',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (dorm.hasLocation) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      'Pinned',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
              if (dorm.amenities.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final amenity in dorm.amenities.take(4))
                      Chip(
                        label: Text(amenity),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}