import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';
import 'auth/onboarding_welcome_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final ValueChanged<int> onNavigateTab;

  const ProfileScreen({
    super.key,
    this.userName = 'Elena',
    required this.onNavigateTab,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _quietHoursNotifications = true;

  void _editProfileDialog(DormioAppState state) {
    final nameCtrl = TextEditingController(text: state.fullName);
    final uniCtrl = TextEditingController(text: state.university);
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: DormioColors.primaryBackground,
              title: const Text('Edit Profile'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    onChanged: (_) {
                      if (errorText != null) setDialogState(() => errorText = null);
                    },
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: uniCtrl,
                    onChanged: (_) {
                      if (errorText != null) setDialogState(() => errorText = null);
                    },
                    decoration: const InputDecoration(labelText: 'University'),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nextName = nameCtrl.text.trim();
                    final nextUni = uniCtrl.text.trim();
                    if (nextName.isEmpty && nextUni.isEmpty) {
                      setDialogState(() => errorText = 'Enter a name or university to save.');
                      return;
                    }
                    state.updateProfile(
                      fullName: nextName.isEmpty ? state.fullName : nextName,
                      university: nextUni.isEmpty ? state.university : nextUni,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated.')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DormioColors.darkOlive,
                    foregroundColor: DormioColors.white,
                  ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _inviteFlatmateDialog(DormioAppState state) {
    final emailCtrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: DormioColors.primaryBackground,
              title: Text('Invite Flatmate to ${state.currentHomeDisplay}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) {
                      if (errorText != null) setDialogState(() => errorText = null);
                    },
                    decoration: const InputDecoration(hintText: 'flatmate@ust.edu.ph'),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final targetEmail = emailCtrl.text.trim();
                    if (targetEmail.isEmpty || !targetEmail.contains('@')) {
                      setDialogState(() => errorText = 'Please enter a valid email address.');
                      return;
                    }
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Invite link sent to $targetEmail.')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DormioColors.darkOlive,
                    foregroundColor: DormioColors.white,
                  ),
                  child: const Text('Send Invite'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const OnboardingWelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final netPos = state.netPosition;
    final netFormatted = '${netPos >= 0 ? '+' : ''}₱${netPos.toStringAsFixed(0)}';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DormioTopAppHeader(title: 'Profile', onProfileTap: () {}),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26),
                      ),
                      Text(
                        'Manage your sanctuary & flatmates',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                _CircleActionIcon(
                  icon: Icons.edit_outlined,
                  onTap: () => _editProfileDialog(state),
                ),
                const SizedBox(width: 8),
                _CircleActionIcon(
                  icon: Icons.settings_outlined,
                  onTap: () {
                    setState(() => _quietHoursNotifications = !_quietHoursNotifications);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Quiet-hours reminders ${_quietHoursNotifications ? 'enabled' : 'muted'}.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DormioColors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: DormioColors.secondaryBackground,
                            child: const Icon(Icons.person, size: 36, color: DormioColors.text),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: DormioColors.darkOlive,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, size: 12, color: DormioColors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.fullName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Student • ${state.university}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: DormioColors.softSagePill,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified, size: 13, color: DormioColors.darkOlive),
                                  SizedBox(width: 5),
                                  Text(
                                    'Verified Tenant • ★ 4.9',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: DormioColors.darkOlive,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DormioColors.secondaryBackground.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: DormioColors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.home_outlined, size: 18, color: DormioColors.darkOlive),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CURRENT HOME',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: DormioColors.mutedText,
                                ),
                              ),
                              Text(
                                state.currentHomeDisplay,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: DormioColors.text,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: DormioColors.beige.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            "Resident since Aug '23",
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: DormioColors.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ProfileStatTile(
                    icon: Icons.favorite_border,
                    iconBg: DormioColors.secondaryBackground,
                    value: '${state.savedListingIds.length}',
                    label: 'Saved Stays',
                    onTap: () => widget.onNavigateTab(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProfileStatTile(
                    icon: Icons.payments_outlined,
                    iconBg: DormioColors.softSagePill,
                    value: netFormatted,
                    valueColor: DormioColors.darkOlive,
                    label: 'Expense Pos.',
                    onTap: () => widget.onNavigateTab(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProfileStatTile(
                    icon: Icons.check_circle_outline,
                    iconBg: DormioColors.secondaryBackground,
                    value: '${state.completedChoresCount}',
                    label: 'Chores Done',
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('Household Flatmates', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: DormioColors.secondaryBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '3 Active',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DormioColors.text),
                  ),
                ),
                const Spacer(),
                Text(
                  'Manage >',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _FlatmateRow(
              name: 'Kenji Sato',
              role: 'Lease Co-signer',
              status: '✓ Chore on track',
              statusBg: DormioColors.softSagePill,
            ),
            const SizedBox(height: 8),
            const _FlatmateRow(
              name: 'Maya Lin',
              role: 'Utilities Coordinator',
              status: '⚖ Balanced',
              statusBg: DormioColors.secondaryBackground,
            ),
            const SizedBox(height: 8),
            const _FlatmateRow(
              name: 'Liam Vance',
              role: 'Student',
              status: '◷ 1 Chore pending',
              statusBg: DormioColors.softPeachPill,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _inviteFlatmateDialog(state),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: Text(
                  'Invite Flatmate to ${state.currentHomeDisplay}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DormioColors.beige,
                  foregroundColor: DormioColors.text,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'LIVING & ACCOUNT SETTINGS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
                color: DormioColors.mutedText,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: DormioColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.favorite_border,
                    title: 'Saved Properties & Shortlists',
                    subtitle: '${state.savedListingIds.length} houses saved',
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  const Divider(height: 1, color: DormioColors.secondaryBackground),
                  _SettingsRow(
                    icon: Icons.description_outlined,
                    title: 'Household Rules & Lease Agreement',
                    subtitle: 'Updated July 2024',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Quiet hours: 10:00 PM – 7:00 AM daily.')),
                      );
                    },
                  ),
                  const Divider(height: 1, color: DormioColors.secondaryBackground),
                  _SettingsRow(
                    icon: Icons.credit_card_outlined,
                    title: 'Payment Methods & Split Preferences',
                    subtitle: 'Default: Auto-split 25%',
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  const Divider(height: 1, color: DormioColors.secondaryBackground),
                  _SettingsRow(
                    icon: Icons.notifications_none,
                    title: 'Notification Settings',
                    subtitle: 'Chores, bills & roommate notes',
                    onTap: () {
                      setState(() => _quietHoursNotifications = !_quietHoursNotifications);
                    },
                  ),
                  const Divider(height: 1, color: DormioColors.secondaryBackground),
                  _SettingsRow(
                    icon: Icons.help_outline,
                    title: 'Support & Community Guidelines',
                    subtitle: '24/7 Concierge and mediation',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('DormIO Concierge is available 24/7.')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () => _editProfileDialog(state),
                child: const Text(
                  'Switch Resident Profile',
                  style: TextStyle(color: DormioColors.text, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Center(
              child: TextButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, size: 17, color: DormioColors.mutedText),
                label: Text(
                  'Log Out of ${state.currentDormUnit}',
                  style: const TextStyle(color: DormioColors.mutedText, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: DormioColors.secondaryBackground,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: DormioColors.text),
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String value;
  final Color valueColor;
  final String label;
  final VoidCallback onTap;

  const _ProfileStatTile({
    required this.icon,
    required this.iconBg,
    required this.value,
    this.valueColor = DormioColors.text,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: DormioColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: DormioColors.darkOlive),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: valueColor),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatmateRow extends StatelessWidget {
  final String name;
  final String role;
  final String status;
  final Color statusBg;

  const _FlatmateRow({
    required this.name,
    required this.role,
    required this.status,
    required this.statusBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: DormioColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: DormioColors.secondaryBackground,
            child: const Icon(Icons.person, color: DormioColors.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: DormioColors.text),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(role, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DormioColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: DormioColors.secondaryBackground.withValues(alpha: 0.7),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: DormioColors.darkOlive),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: DormioColors.text),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, color: DormioColors.mutedText),
    );
  }
}