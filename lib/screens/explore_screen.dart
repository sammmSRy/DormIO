import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';

class DormListing {
  final String id;
  final String name;
  final String location;
  final String roomType;
  final int monthlyRent;
  final double rating;
  final int matchPercent;
  final String availability;
  final String distanceText;
  final String specs;
  final List<String> amenities;
  final String description;
  final Offset mapAnchor; // Relative x, y in [0..1]

  const DormListing({
    required this.id,
    required this.name,
    required this.location,
    required this.roomType,
    required this.monthlyRent,
    required this.rating,
    required this.matchPercent,
    required this.availability,
    required this.distanceText,
    required this.specs,
    required this.amenities,
    required this.description,
    required this.mapAnchor,
  });
}

class ExploreScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const ExploreScreen({super.key, this.onNavigateTab});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController =
      TextEditingController(text: 'Near University of Santo Tomas');

  bool _isMapView = true;
  bool _max600Filter = true;
  bool _privateRoomFilter = true;
  String _selectedAmenity = 'All';
  String _selectedAvailability = 'All';
  String _selectedId = 'ut5';
  double _zoom = 1.0;

  static const List<DormListing> _listings = [
    DormListing(
      id: 'ut5',
      name: 'University Tower 5',
      location: 'España Blvd, Sampaloc, Manila',
      roomType: 'Private Room',
      monthlyRent: 580,
      rating: 4.9,
      matchPercent: 96,
      availability: 'Available Sept 1',
      distanceText: '0.4 km from Campus',
      specs: '1 Bed • 1 Bath • 32m²',
      amenities: ['Wi-Fi', 'Study Lounge', 'Aircon', 'Laundry'],
      description:
          'Sunlit studio loft near UST gates with quiet study nooks, 24/7 security, and mindful roommate matching.',
      mapAnchor: Offset(0.56, 0.44),
    ),
    DormListing(
      id: 'bs',
      name: 'Bahay Sampaguita',
      location: 'Dapitan St, Sampaloc, Manila',
      roomType: 'Shared Dorm',
      monthlyRent: 420,
      rating: 4.8,
      matchPercent: 92,
      availability: 'Available Now',
      distanceText: '0.6 km from Campus',
      specs: '1 Bed in 3-Bed • 40m²',
      amenities: ['Wi-Fi', 'Kitchen', 'Aircon'],
      description:
          'Calm wood-and-tatami inspired student residence with shared dining table and fair weekly chore rotation.',
      mapAnchor: Offset(0.26, 0.34),
    ),
    DormListing(
      id: 'ds',
      name: 'Dapitan Studio',
      location: 'Dapitan St, Manila',
      roomType: 'Private Room',
      monthlyRent: 490,
      rating: 4.7,
      matchPercent: 89,
      availability: 'Available Sept 1',
      distanceText: '1.2 km from University',
      specs: '1 Bed • 1 Bath • 26m²',
      amenities: ['Wi-Fi', 'Study Lounge', 'Laundry'],
      description:
          'Compact, well-ventilated student unit ideal for focused review sessions and low-noise living.',
      mapAnchor: Offset(0.22, 0.50),
    ),
    DormListing(
      id: 'll',
      name: 'Lacson Loft',
      location: 'Antonio H. Lacson Ave, Manila',
      roomType: 'Private Room',
      monthlyRent: 650,
      rating: 4.9,
      matchPercent: 94,
      availability: 'Available Oct 1',
      distanceText: '0.7 km from Campus',
      specs: '1 Bed • 1 Bath • 36m²',
      amenities: ['Wi-Fi', 'Aircon', 'Gym', 'Laundry'],
      description:
          'Modern loft apartment with dedicated work desk, high-speed fiber internet, and rooftop relaxation deck.',
      mapAnchor: Offset(0.64, 0.36),
    ),
    DormListing(
      id: 'es',
      name: 'España Sanctuary',
      location: 'España Blvd, Manila',
      roomType: 'Private Room',
      monthlyRent: 710,
      rating: 4.8,
      matchPercent: 91,
      availability: 'Available Now',
      distanceText: '0.3 km from Campus',
      specs: '1 Bed • 1 Bath • 38m²',
      amenities: ['Wi-Fi', 'Aircon', 'Study Lounge', 'Gym'],
      description:
          'Steps away from campus with sound-insulated windows, filtered water station, and co-living pantry.',
      mapAnchor: Offset(0.56, 0.56),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DormListing> get _filteredListings {
    final query = _searchController.text.trim().toLowerCase();
    return _listings.where((item) {
      if (_max600Filter && item.monthlyRent > 600) return false;
      if (_privateRoomFilter && item.roomType != 'Private Room') return false;
      if (_selectedAmenity != 'All' && !item.amenities.contains(_selectedAmenity)) {
        return false;
      }
      if (_selectedAvailability != 'All' &&
          !item.availability.toLowerCase().contains(_selectedAvailability.toLowerCase())) {
        return false;
      }
      if (query.isNotEmpty &&
          !query.contains('santo tomas') &&
          !query.contains('ust') &&
          !item.name.toLowerCase().contains(query) &&
          !item.location.toLowerCase().contains(query) &&
          !item.roomType.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _toggleSave(DormioAppState state, String id, String name) {
    final wasSaved = state.savedListingIds.contains(id);
    state.toggleSavedListing(id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasSaved ? 'Removed $name from bookmarks.' : 'Bookmarked $name.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: DormioColors.primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: DormioColors.beige,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Filter Dormitories', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      FilterChip(
                        label: const Text('Max ₱600'),
                        selected: _max600Filter,
                        onSelected: (v) {
                          setModalState(() => _max600Filter = v);
                          setState(() => _max600Filter = v);
                        },
                      ),
                      FilterChip(
                        label: const Text('Private Room'),
                        selected: _privateRoomFilter,
                        onSelected: (v) {
                          setModalState(() => _privateRoomFilter = v);
                          setState(() => _privateRoomFilter = v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Amenity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['All', 'Wi-Fi', 'Study Lounge', 'Aircon', 'Laundry'].map((amenity) {
                      final active = _selectedAmenity == amenity;
                      return ChoiceChip(
                        label: Text(amenity),
                        selected: active,
                        selectedColor: DormioColors.primaryAccent,
                        labelStyle: TextStyle(
                          color: active ? DormioColors.white : DormioColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setModalState(() => _selectedAmenity = amenity);
                          setState(() => _selectedAmenity = amenity);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text('Availability', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['All', 'Now', 'Sept 1', 'Oct 1'].map((avail) {
                      final active = _selectedAvailability == avail;
                      return ChoiceChip(
                        label: Text(avail == 'All' ? 'Any Date' : avail),
                        selected: active,
                        selectedColor: DormioColors.darkOlive,
                        labelStyle: TextStyle(
                          color: active ? DormioColors.white : DormioColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setModalState(() => _selectedAvailability = avail);
                          setState(() => _selectedAvailability = avail);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DormioColors.darkOlive,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openPropertyDetails(DormioAppState state, DormListing listing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DormioColors.primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isSaved = state.savedListingIds.contains(listing.id);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DormioColors.beige,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 170,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDCC9AE), Color(0xFFB39B7D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Center(child: Icon(Icons.bed_outlined, size: 54, color: DormioColors.white)),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: DormioColors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            listing.availability,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: DormioColors.softSagePill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${listing.matchPercent}% match',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: DormioColors.darkOlive,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        listing.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '₱${listing.monthlyRent}/mo',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: DormioColors.darkOlive,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${listing.location} • ${listing.distanceText}', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(listing.specs, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                const SizedBox(height: 12),
                Text(listing.description, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                Text('Amenities', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: listing.amenities.map((a) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: DormioColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(a, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    SizedBox(
                      height: 50,
                      width: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          _toggleSave(state, listing.id, listing.name);
                          Navigator.pop(ctx);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: DormioColors.white,
                          side: const BorderSide(color: DormioColors.beige),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Icon(
                          isSaved ? Icons.favorite : Icons.favorite_border,
                          color: isSaved ? Colors.redAccent : DormioColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Viewing request sent for ${listing.name}.')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DormioColors.darkOlive,
                            foregroundColor: DormioColors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Request Room Tour', style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final listings = _filteredListings;
    DormListing? selected;
    if (listings.isNotEmpty) {
      selected = listings.firstWhere(
        (item) => item.id == _selectedId,
        orElse: () => listings.first,
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          DormioTopAppHeader(
            title: 'Explore',
            onProfileTap: () => widget.onNavigateTab?.call(4),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search location, university, or city',
                          prefixIcon: const Icon(Icons.search, color: DormioColors.mutedText),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18, color: DormioColors.mutedText),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: DormioColors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: DormioColors.beige.withValues(alpha: 0.6)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: DormioColors.beige.withValues(alpha: 0.6)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: _openFilterSheet,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: DormioColors.secondaryBackground,
                          foregroundColor: DormioColors.darkOlive,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Icon(Icons.my_location, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (_max600Filter)
                        _ActiveFilterChip(
                          label: 'Max ₱600  ×',
                          onTap: () => setState(() => _max600Filter = false),
                        ),
                      if (_max600Filter) const SizedBox(width: 8),
                      if (_privateRoomFilter)
                        _ActiveFilterChip(
                          label: 'Private Room',
                          onTap: () => setState(() => _privateRoomFilter = false),
                        ),
                      if (_privateRoomFilter) const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: DormioColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DormioColors.beige.withValues(alpha: 0.7)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ModeToggleButton(
                              icon: Icons.map_outlined,
                              label: 'Map',
                              active: _isMapView,
                              onTap: () => setState(() => _isMapView = true),
                            ),
                            _ModeToggleButton(
                              icon: Icons.format_list_bulleted,
                              label: 'List',
                              active: !_isMapView,
                              onTap: () => setState(() => _isMapView = false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: listings.isEmpty
                ? _EmptySearchState(
                    onReset: () {
                      setState(() {
                        _max600Filter = false;
                        _privateRoomFilter = false;
                        _selectedAmenity = 'All';
                        _selectedAvailability = 'All';
                        _searchController.clear();
                      });
                    },
                  )
                : _isMapView
                    ? _buildMapCanvas(state, listings, selected!)
                    : _buildListCanvas(state, listings),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCanvas(DormioAppState state, List<DormListing> listings, DormListing selected) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mapWidth = (constraints.maxWidth - 24).clamp(120.0, 900.0);
        final mapHeight = constraints.maxHeight.clamp(180.0, 900.0);

        return Stack(
          children: [
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE6),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: DormioColors.beige),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: CustomPaint(
                    painter: _CampusGridMapPainter(zoom: _zoom),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: DormioColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: DormioColors.text.withValues(alpha: 0.08),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_outlined, size: 15, color: DormioColors.text),
                      SizedBox(width: 6),
                      Text(
                        'UST • España',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DormioColors.text),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ...listings.map((item) {
              final isSelected = item.id == selected.id;
              final leftPos = (item.mapAnchor.dx * mapWidth)
                  .clamp(24.0, (mapWidth - 110).clamp(24.0, 600.0));
              final topPos = (item.mapAnchor.dy * mapHeight)
                  .clamp(52.0, (mapHeight - 230).clamp(52.0, 500.0));

              return Positioned(
                left: leftPos,
                top: topPos,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedId = item.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? DormioColors.darkOlive : DormioColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? DormioColors.darkOlive : DormioColors.beige,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: DormioColors.text.withValues(alpha: 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      isSelected ? '• ₱${item.monthlyRent}/mo' : '₱${item.monthlyRent}/mo',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? DormioColors.white : DormioColors.text,
                      ),
                    ),
                  ),
                ),
              );
            }),
            Positioned(
              top: 16,
              right: 22,
              child: Column(
                children: [
                  _MapToolButton(
                    icon: Icons.explore_outlined,
                    onTap: () => setState(() => _zoom = 1.0),
                  ),
                  const SizedBox(height: 8),
                  _MapToolButton(
                    icon: Icons.add,
                    onTap: () => setState(() => _zoom = (_zoom + 0.15).clamp(0.8, 1.5)),
                  ),
                  const SizedBox(height: 8),
                  _MapToolButton(
                    icon: Icons.remove,
                    onTap: () => setState(() => _zoom = (_zoom - 0.15).clamp(0.8, 1.5)),
                  ),
                  const SizedBox(height: 8),
                  _MapToolButton(
                    icon: Icons.near_me_outlined,
                    onTap: () {
                      setState(() {
                        _zoom = 1.0;
                        _selectedId = 'ut5';
                      });
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 14,
              child: _SelectedDormSheetCard(
                listing: selected,
                isSaved: state.savedListingIds.contains(selected.id),
                onToggleSave: () => _toggleSave(state, selected!.id, selected.name),
                onViewDetails: () => _openPropertyDetails(state, selected!),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListCanvas(DormioAppState state, List<DormListing> listings) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      itemCount: listings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = listings[index];
        return _SelectedDormSheetCard(
          listing: item,
          isSaved: state.savedListingIds.contains(item.id),
          onToggleSave: () => _toggleSave(state, item.id, item.name),
          onViewDetails: () => _openPropertyDetails(state, item),
        );
      },
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ActiveFilterChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: DormioColors.darkOlive,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: const TextStyle(color: DormioColors.white, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ModeToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeToggleButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? DormioColors.secondaryBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: DormioColors.text),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: DormioColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapToolButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapToolButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DormioColors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 19, color: DormioColors.text),
        ),
      ),
    );
  }
}

class _SelectedDormSheetCard extends StatelessWidget {
  final DormListing listing;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onViewDetails;

  const _SelectedDormSheetCard({
    required this.listing,
    required this.isSaved,
    required this.onToggleSave,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DormioColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: DormioColors.text.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 4,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: DormioColors.beige,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: 96,
                    height: 92,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFDCC9AE), Color(0xFFB39B7D)],
                      ),
                    ),
                    child: const Icon(Icons.bed_outlined, color: DormioColors.white, size: 32),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: DormioColors.text.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        listing.availability,
                        style: const TextStyle(color: DormioColors.white, fontSize: 9, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '₱${listing.monthlyRent}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: DormioColors.text,
                                ),
                              ),
                              const TextSpan(
                                text: '/mo',
                                style: TextStyle(fontSize: 12, color: DormioColors.mutedText),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: DormioColors.softSagePill,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${listing.matchPercent}% match',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: DormioColors.darkOlive,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      listing.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      listing.specs,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.directions_walk, size: 13, color: DormioColors.mutedText),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            listing.distanceText,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.wifi, size: 16, color: DormioColors.mutedText),
              const SizedBox(width: 10),
              const Icon(Icons.chair_outlined, size: 16, color: DormioColors.mutedText),
              const SizedBox(width: 10),
              const Icon(Icons.ac_unit, size: 16, color: DormioColors.mutedText),
              const SizedBox(width: 10),
              const Icon(Icons.local_laundry_service_outlined, size: 16, color: DormioColors.mutedText),
              const Spacer(),
              Text('+4 more', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: OutlinedButton(
                  onPressed: onToggleSave,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: DormioColors.secondaryBackground.withValues(alpha: 0.6),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Icon(
                    isSaved ? Icons.favorite : Icons.favorite_border,
                    color: isSaved ? Colors.redAccent : DormioColors.text,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onViewDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DormioColors.darkOlive,
                      foregroundColor: DormioColors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('View Details', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptySearchState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 42, color: DormioColors.mutedText),
            const SizedBox(height: 10),
            Text('No dorms match your filters', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Try clearing your price or room type filter to see more student spaces.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampusGridMapPainter extends CustomPainter {
  final double zoom;

  const _CampusGridMapPainter({required this.zoom});

  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()..color = const Color(0xFFEAE3D5);
    final roadPaint = Paint()
      ..color = DormioColors.white
      ..strokeWidth = 6 * zoom;
    final avenuePaint = Paint()
      ..color = const Color(0xFFF6C28B)
      ..strokeWidth = 8 * zoom;

    for (double x = 24; x < size.width; x += 64 * zoom) {
      for (double y = 24; y < size.height; y += 64 * zoom) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 42 * zoom, 42 * zoom),
            const Radius.circular(6),
          ),
          blockPaint,
        );
      }
    }

    for (double y = 56; y < size.height; y += 64 * zoom) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }
    for (double x = 56; x < size.width; x += 64 * zoom) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    canvas.drawLine(
      Offset(size.width * 0.25, 0),
      Offset(size.width * 0.78, size.height),
      avenuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CampusGridMapPainter oldDelegate) => oldDelegate.zoom != zoom;
}