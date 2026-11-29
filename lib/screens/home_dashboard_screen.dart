import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';

class HomeDashboardScreen extends StatefulWidget {
  final String userName;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenMessages;

  const HomeDashboardScreen({
    super.key,
    this.userName = 'Elena',
    required this.onNavigateTab,
    required this.onOpenMessages,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSave(DormioAppState state, String id, String name) {
    final wasSaved = state.savedListingIds.contains(id);
    state.toggleSavedListing(id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasSaved ? 'Removed $name from saved.' : 'Saved $name to your list.',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final activeUser =
        (widget.userName.trim().isNotEmpty && widget.userName != 'Elena')
            ? widget.userName.trim()
            : state.userName;

    final dueTodayCount = state.chores
        .where((c) => c.status != ChoreStatus.completed && c.dayNumber == 18)
        .length;
    final pendingAmount = state.electricitySettled ? 0.0 : state.pendingSettlementTotal;
    final unreadCount = state.totalUnreadMessages;

    final topThread = state.threads.firstWhere(
      (t) => t.id == 'kenji',
      orElse: () => state.threads.first,
    );
    final latestMessageText = topThread.messages.isNotEmpty
        ? topThread.messages.last.text
        : topThread.subtitle;

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const DormioLogoMark(size: 32),
                  const SizedBox(width: 10),
                  Text('DormIO', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17)),
                  const Spacer(),
                  Text(
                    'Home',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DormioColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => widget.onNavigateTab(4),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: DormioColors.beige,
                      child: const Icon(Icons.person, color: DormioColors.text, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: DormioColors.secondaryBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.near_me_outlined, size: 13, color: DormioColors.mutedText),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        state.areaLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: DormioColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Good morning, $activeUser',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: DormioColors.secondaryBackground,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '$dueTodayCount chores due today & $unreadCount unread messages.',
                            ),
                          ),
                        );
                      },
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.notifications_none, color: DormioColors.text, size: 22),
                          if (dueTodayCount > 0 || unreadCount > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (_) => widget.onNavigateTab(1),
                      decoration: InputDecoration(
                        hintText: 'Search apartments, dorms, rooms...',
                        prefixIcon: const Icon(Icons.search, color: DormioColors.mutedText),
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
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => widget.onNavigateTab(1),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: DormioColors.primaryAccent,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.tune, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _QuickSummaryTile(
                      icon: Icons.map_outlined,
                      iconBg: DormioColors.secondaryBackground,
                      title: 'Explore Map',
                      badgeText: '24 nearby',
                      badgeBg: DormioColors.secondaryBackground,
                      onTap: () => widget.onNavigateTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickSummaryTile(
                      icon: Icons.payments_outlined,
                      iconBg: DormioColors.softPeachPill,
                      title: 'Expenses',
                      badgeText: '₱${pendingAmount.toStringAsFixed(0)} pending',
                      badgeBg: DormioColors.softPeachPill,
                      onTap: () => widget.onNavigateTab(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickSummaryTile(
                      icon: Icons.task_alt,
                      iconBg: DormioColors.softSagePill,
                      title: 'Chores Due',
                      badgeText: '$dueTodayCount due today',
                      badgeBg: DormioColors.softSagePill,
                      onTap: () => widget.onNavigateTab(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: DormioColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(radius: 4, backgroundColor: DormioColors.primaryAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.currentDormUnit,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const _RoommateMiniStack(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => widget.onNavigateTab(3),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: DormioColors.primaryBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: DormioColors.softSagePill,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.cleaning_services_outlined, size: 18, color: DormioColors.darkOlive),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Kitchen Counter & Trash',
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: DormioColors.text),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Assigned to Kenji',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: DormioColors.secondaryBackground,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Tomorrow',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: DormioColors.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: DormioColors.primaryBackground,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: DormioColors.softPeachPill,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.bolt_outlined, size: 18, color: DormioColors.darkOlive),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Electricity bill divided',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: DormioColors.text),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  state.electricitySettled ? 'Settled with Maya' : '₱34.50 owed to Maya',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            onPressed: () {
                              state.toggleElectricitySettled();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    state.electricitySettled
                                        ? 'Marked ₱34.50 electricity share as settled.'
                                        : 'Electricity share reopened.',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  state.electricitySettled ? DormioColors.softSagePill : DormioColors.beige,
                              foregroundColor: DormioColors.text,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: Text(
                              state.electricitySettled ? 'Settled' : 'Settle',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tenant messages', style: Theme.of(context).textTheme.titleMedium),
                  GestureDetector(
                    onTap: widget.onOpenMessages,
                    child: Text(
                      'View all',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: DormioColors.darkOlive,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: widget.onOpenMessages,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DormioColors.secondaryBackground.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: DormioColors.beige,
                        child: Icon(Icons.person, color: DormioColors.text),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topThread.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: DormioColors.text),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              latestMessageText,
                              style: const TextStyle(fontSize: 12, color: DormioColors.mutedText),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$unreadCount unread messages',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: DormioColors.primaryAccent,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(color: DormioColors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      const Icon(Icons.chevron_right, color: DormioColors.mutedText),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Curated Living Spaces', style: Theme.of(context).textTheme.titleMedium),
                        Text('Verified peaceful communal abodes', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigateTab(1),
                    child: const Text(
                      'See all >',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DormioColors.mutedText),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ListingPreviewCard(
                id: 'ut5',
                title: 'University Tower 5',
                subtitle: 'Studio Loft • 2 Roommates max',
                priceText: '₱580',
                rating: '4.9',
                badgeLabel: 'Verified Host',
                badgeIcon: Icons.verified_outlined,
                isSaved: state.savedListingIds.contains('ut5'),
                onToggleSave: () => _toggleSave(state, 'ut5', 'University Tower 5'),
                onViewDetails: () => widget.onNavigateTab(1),
                accentStart: const Color(0xFFDCC9AE),
                accentEnd: const Color(0xFFB39B7D),
              ),
              const SizedBox(height: 12),
              _ListingPreviewCard(
                id: 'bs',
                title: 'Bahay Sampaguita',
                subtitle: '1 Bed in 3-Bed Dorm • Tatami Suite',
                priceText: '₱420',
                rating: '4.8',
                badgeLabel: 'Quiet Co-living',
                badgeIcon: Icons.eco_outlined,
                isSaved: state.savedListingIds.contains('bs'),
                onToggleSave: () => _toggleSave(state, 'bs', 'Bahay Sampaguita'),
                onViewDetails: () => widget.onNavigateTab(1),
                accentStart: const Color(0xFFC9D4BE),
                accentEnd: const Color(0xFF9FB08E),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recently Viewed', style: Theme.of(context).textTheme.titleMedium),
                  Text('Based on your activity', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _RecentlyViewedTile(
                      title: 'Dapitan Studio',
                      price: '₱490/mo',
                      distance: '1.2 km from University',
                      onTap: () => widget.onNavigateTab(1),
                    ),
                    const SizedBox(width: 10),
                    _RecentlyViewedTile(
                      title: 'Lacson Loft',
                      price: '₱540/mo',
                      distance: '0.7 km from University',
                      onTap: () => widget.onNavigateTab(1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSummaryTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String badgeText;
  final Color badgeBg;
  final VoidCallback onTap;

  const _QuickSummaryTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.badgeText,
    required this.badgeBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: DormioColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: DormioColors.darkOlive),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DormioColors.text),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
              child: Text(
                badgeText,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: DormioColors.text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoommateMiniStack extends StatelessWidget {
  const _RoommateMiniStack();

  @override
  Widget build(BuildContext context) {
    const colors = [DormioColors.beige, DormioColors.softSagePill, DormioColors.softPeachPill];
    return SizedBox(
      width: 64,
      height: 24,
      child: Stack(
        children: List.generate(3, (i) {
          return Positioned(
            left: i * 18.0,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: colors[i],
              child: const Icon(Icons.person, size: 14, color: DormioColors.text),
            ),
          );
        }),
      ),
    );
  }
}

class _ListingPreviewCard extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final String priceText;
  final String rating;
  final String badgeLabel;
  final IconData badgeIcon;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onViewDetails;
  final Color accentStart;
  final Color accentEnd;

  const _ListingPreviewCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.rating,
    required this.badgeLabel,
    required this.badgeIcon,
    required this.isSaved,
    required this.onToggleSave,
    required this.onViewDetails,
    required this.accentStart,
    required this.accentEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DormioColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 155,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  gradient: LinearGradient(
                    colors: [accentStart, accentEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.bed_outlined, size: 48, color: DormioColors.white),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: DormioColors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 14, color: DormioColors.primaryAccent),
                      const SizedBox(width: 5),
                      Text(
                        badgeLabel,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DormioColors.text),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: InkWell(
                  onTap: onToggleSave,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: DormioColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSaved ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isSaved ? Colors.redAccent : DormioColors.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: DormioColors.secondaryBackground,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 13, color: Colors.amber),
                          const SizedBox(width: 3),
                          Text(rating, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: priceText,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: DormioColors.text,
                              ),
                            ),
                            const TextSpan(
                              text: ' / month',
                              style: TextStyle(fontSize: 12, color: DormioColors.mutedText),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onViewDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DormioColors.beige,
                        foregroundColor: DormioColors.text,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('View Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentlyViewedTile extends StatelessWidget {
  final String title;
  final String price;
  final String distance;
  final VoidCallback onTap;

  const _RecentlyViewedTile({
    required this.title,
    required this.price,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 175,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: DormioColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: DormioColors.text),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: DormioColors.darkOlive),
            ),
            const SizedBox(height: 2),
            Text(
              distance,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}