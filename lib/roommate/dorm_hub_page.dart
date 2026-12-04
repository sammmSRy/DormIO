import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../chat/conversation_page.dart';
import '../core/firestore_paths.dart';
import '../repositories/repositories.dart';
import '../widgets/dormio_logo.dart';
import 'chores_page.dart';
import 'expenses_page.dart';

class DormHubPage extends StatefulWidget {
  const DormHubPage({super.key});

  @override
  State<DormHubPage> createState() => _DormHubPageState();
}

class _DormHubPageState extends State<DormHubPage> {
  String? _selectedDormId;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<List<Dormitory>> _loadMyDorms(String uid) async {
    final col = FirebaseFirestore.instance.collection(FirestorePaths.dormitories);
    final results = await Future.wait([
      col.where('residentIds', arrayContains: uid).get(),
      col.where('ownerId', isEqualTo: uid).get(),
    ]);

    final byId = <String, Dormitory>{};
    for (final snap in results) {
      for (final doc in snap.docs) {
        byId[doc.id] = Dormitory.fromDoc(doc);
      }
    }
    return byId.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to access your dorm hub.')),
      );
    }

    return FutureBuilder<List<Dormitory>>(
      future: _loadMyDorms(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DormioLogo(size: 28, borderRadius: 7),
                  SizedBox(width: 10),
                  Text('My Dorm'),
                ],
              ),
            ),
            body: Center(child: Text('Error loading dorm: ${snapshot.error}')),
          );
        }

        final dorms = snapshot.data ?? [];
        if (dorms.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DormioLogo(size: 28, borderRadius: 7),
                  SizedBox(width: 10),
                  Text('My Dorm'),
                ],
              ),
            ),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You are not an active resident or host of a dorm yet.\n'
                  'Once a reservation is approved, your shared Chores, Expenses, and Dormmates will appear here.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final activeDorm = dorms.firstWhere(
          (d) => d.id == _selectedDormId,
          orElse: () => dorms.first,
        );

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  const DormioLogo(size: 28, borderRadius: 7),
                  const SizedBox(width: 10),
                  Flexible(
                    child: dorms.length == 1
                        ? Text(
                            activeDorm.name,
                            overflow: TextOverflow.ellipsis,
                          )
                        : DropdownButton<String>(
                            isExpanded: true,
                            value: activeDorm.id,
                            underline: const SizedBox.shrink(),
                            items: [
                              for (final d in dorms)
                                DropdownMenuItem(
                                  value: d.id,
                                  child: Text(
                                    d.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedDormId = val),
                          ),
                  ),
                ],
              ),
              bottom: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.checklist), text: 'Chores'),
                  Tab(icon: Icon(Icons.receipt_long), text: 'Expenses'),
                  Tab(icon: Icon(Icons.people_outline), text: 'Dormmates'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                ChoresPage(dorm: activeDorm),
                ExpensesPage(dorm: activeDorm),
                _DormmatesTab(dorm: activeDorm),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DormmatesTab extends StatefulWidget {
  const _DormmatesTab({required this.dorm});

  final Dormitory dorm;

  @override
  State<_DormmatesTab> createState() => _DormmatesTabState();
}

class _DormmatesTabState extends State<_DormmatesTab> {
  final _users = UserRepository();
  final _messages = MessageRepository();
  final Map<String, Future<AppUser?>> _userCache = {};

  String? _openingUid;
  bool _openingGroup = false;

  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;

  List<String> get _orderedMemberIds {
    final me = _currentUid;
    final unique = <String>{
      widget.dorm.ownerId,
      ...widget.dorm.residentIds,
    }.where((id) => id.isNotEmpty).toList();

    unique.sort((a, b) {
      if (a == me) return -1;
      if (b == me) return 1;
      if (a == widget.dorm.ownerId) return -1;
      if (b == widget.dorm.ownerId) return 1;
      return 0;
    });
    return unique;
  }

  Future<AppUser?> _getUser(String uid) =>
      _userCache.putIfAbsent(uid, () => _users.getUser(uid));

  Future<void> _openGroupChat() async {
    final me = _currentUid;
    if (me == null || _openingGroup) return;

    setState(() => _openingGroup = true);
    try {
      final convId = await _messages.getOrCreateDormGroupChat(
        dormId: widget.dorm.id,
        memberIds: _orderedMemberIds,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationPage(
            conversationId: convId,
            title: '${widget.dorm.name} (Group)',
            dormId: widget.dorm.id,
          ),
        ),
      );
    } on DbException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open group chat: ${e.message ?? e.code}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingGroup = false);
    }
  }

  Future<void> _startChat(String otherUid, String displayName) async {
    final me = _currentUid;
    if (me == null || me == otherUid || _openingUid != null) return;

    setState(() => _openingUid = otherUid);
    try {
      final convId = await _messages.getOrCreateConversation(
        me,
        otherUid,
        dormId: widget.dorm.id,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationPage(
            conversationId: convId,
            title: displayName,
            dormId: widget.dorm.id,
          ),
        ),
      );
    } on DbException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open chat: ${e.message ?? e.code}')),
      );
    } finally {
      if (mounted) setState(() => _openingUid = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = _orderedMemberIds;
    final me = _currentUid;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- Dorm-Wide Group Chat Banner ----------
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: const Icon(Icons.groups_rounded),
            ),
            title: const Text(
              'Dorm Group Chat',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'All ${members.length} member(s) · Host & roommates',
            ),
            trailing: FilledButton.icon(
              onPressed: _openingGroup ? null : _openGroupChat,
              icon: _openingGroup
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.forum_outlined, size: 18),
              label: const Text('Open'),
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (members.length <= 1)
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              children: [
                Icon(
                  Icons.group_outlined,
                  size: 44,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(height: 10),
                const Text(
                  'No other dormmates yet',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Once residents are approved, they will appear below for 1-on-1 messages and automatically join the group thread.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

        for (final memberUid in members) ...[
          _buildMemberTile(
            context: context,
            memberUid: memberUid,
            isMe: memberUid == me,
            isHost: memberUid == widget.dorm.ownerId,
            isOpening: _openingUid == memberUid,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildMemberTile({
    required BuildContext context,
    required String memberUid,
    required bool isMe,
    required bool isHost,
    required bool isOpening,
  }) {
    final theme = Theme.of(context);

    return FutureBuilder<AppUser?>(
      future: _getUser(memberUid),
      builder: (context, snap) {
        final user = snap.data;
        final rawName = user?.fullName.trim() ?? '';
        final displayName = rawName.isNotEmpty
            ? rawName
            : (isHost ? 'Dorm Host' : 'Roommate');
        final initials = displayName[0].toUpperCase();
        final roleText = isHost ? 'Host' : 'Roommate';
        final subtitleParts = <String>[
          roleText,
          if (user?.phone.isNotEmpty == true) user!.phone,
        ];

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isHost
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.secondaryContainer,
              child: Text(initials),
            ),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    isMe ? '$displayName (You)' : displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (user?.isVerified == true) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.verified,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ],
            ),
            subtitle: Text(subtitleParts.join(' · ')),
            trailing: isMe
                ? null
                : FilledButton.tonalIcon(
                    onPressed: isOpening
                        ? null
                        : () => _startChat(memberUid, displayName),
                    icon: isOpening
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chat_bubble_outline, size: 18),
                    label: const Text('Message'),
                  ),
          ),
        );
      },
    );
  }
}