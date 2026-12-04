import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'chat/chat_list_page.dart';
import 'dev/db_smoke_test_page.dart';
import 'finder/dorm_detail_page.dart';
import 'finder/dorm_finder_page.dart';
import 'host/host_dorms_page.dart';
import 'repositories/repositories.dart';
import 'reservations/reservations_page.dart';
import 'roommate/dorm_hub_page.dart';
import 'widgets/dormio_logo.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _currentIndex = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DormFinderPage(
        onSelectDorm: (dorm) => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DormDetailPage(dorm: dorm)),
        ),
      ),
      const DormHubPage(),
      const ReservationsPage(),
      const ChatListPage(),
      const _ProfileTab(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_work_outlined),
            selectedIcon: Icon(Icons.home_work),
            label: 'My Dorm',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_online_outlined),
            selectedIcon: Icon(Icons.book_online),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _users = UserRepository();

  User? get _authUser => FirebaseAuth.instance.currentUser;

  Future<void> _openEditProfile(AppUser? current) async {
    final uid = _authUser?.uid;
    if (uid == null) return;

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _EditProfileSheet(uid: uid, current: current),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = _authUser;
    if (authUser == null) {
      return const Scaffold(
        body: Center(child: Text('Not signed in.')),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DormioLogo(size: 28, borderRadius: 7),
            SizedBox(width: 10),
            Text('Profile'),
          ],
        ),
      ),
      body: StreamBuilder<AppUser?>(
        stream: _users.watchUser(authUser.uid),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final displayName = profile?.fullName.isNotEmpty == true
              ? profile!.fullName
              : (authUser.isAnonymous ? 'Guest Account' : 'DormIO User');
          final email = profile?.email.isNotEmpty == true
              ? profile!.email
              : (authUser.email ?? 'No email linked');
          final roleLabel = profile?.isHost == true
              ? 'Host · List or Manage'
              : 'Seeker · Looking for a Room';
          final initials = displayName.trim()[0].toUpperCase();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        child: Text(
                          initials,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayName,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (profile?.isVerified == true) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.verified,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(email, style: theme.textTheme.bodyMedium),
                            if (profile?.phone.isNotEmpty == true)
                              Text(
                                profile!.phone,
                                style: theme.textTheme.bodySmall,
                              ),
                            const SizedBox(height: 6),
                            Chip(
                              label: Text(roleLabel),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (profile?.isHost == true)
                ListTile(
                  leading: const Icon(Icons.apartment_outlined),
                  title: const Text('Manage My Listings'),
                  subtitle: const Text(
                    'Post dorms, pin map locations & manage slots',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HostDormsPage()),
                  ),
                ),
              if (profile != null)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit name & phone'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openEditProfile(profile),
                ),
              ListTile(
                leading: const Icon(Icons.developer_mode_outlined),
                title: const Text('Database & sample listings tool'),
                subtitle: const Text('Seed sample dorms or switch test accounts'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DbSmokeTestPage()),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: theme.colorScheme.error),
                title: Text(
                  'Sign Out',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => FirebaseAuth.instance.signOut(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.uid, this.current});

  final String uid;
  final AppUser? current;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _users = UserRepository();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  bool _saving = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.current?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: widget.current?.phone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    if (_saving || _closing || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final cleanName = _nameCtrl.text.trim();
      await _users.updateProfile(
        widget.uid,
        fullName: cleanName,
        phone: _phoneCtrl.text,
      );
      await FirebaseAuth.instance.currentUser?.updateDisplayName(cleanName);
      if (!mounted) return;
      _closing = true;
      FocusScope.of(context).unfocus();
      Navigator.pop(context, true);
    } on DbException catch (e) {
      _showError(e.message);
    } on FirebaseException catch (e) {
      _showError('Could not update profile: ${e.message ?? e.code}');
    } catch (e) {
      _showError('Unexpected error: $e');
    } finally {
      if (mounted && !_closing) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                enabled: !_saving,
                validator: Validators.fullName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                enabled: !_saving,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '+639171234567',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Saving…' : 'Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}