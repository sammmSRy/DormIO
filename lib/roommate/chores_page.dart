import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../repositories/repositories.dart';

class ChoresPage extends StatefulWidget {
  const ChoresPage({super.key, required this.dorm});

  final Dormitory dorm;

  @override
  State<ChoresPage> createState() => _ChoresPageState();
}

class _ChoresPageState extends State<ChoresPage> {
  final _chores = ChoreRepository();
  final _users = UserRepository();
  final Map<String, Future<AppUser?>> _userCache = {};

  String _filter = 'all'; // 'all' | ChoreStatus.pending | ChoreStatus.done

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// All members of this dorm (host + approved residents).
  List<String> get _memberIds => <String>{
        widget.dorm.ownerId,
        ...widget.dorm.residentIds,
      }.where((id) => id.isNotEmpty).toList();

  Future<AppUser?> _getUser(String uid) =>
      _userCache.putIfAbsent(uid, () => _users.getUser(uid));

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'No due date';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  bool _isOverdue(Chore chore) {
    if (chore.isDone || chore.dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return chore.dueDate!.isBefore(today);
  }

  Future<void> _openAddChoreSheet() async {
    final uid = _uid;
    if (uid == null) return;

    final members = _memberIds;
    final titleCtrl = TextEditingController();
    String selectedAssignee =
        members.contains(uid) ? uid : (members.isNotEmpty ? members.first : uid);
    DateTime dueDate = DateTime.now().add(const Duration(days: 1));
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Assign a Chore',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Chore title',
                      hintText: 'e.g., Clean kitchen sink & take out trash',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedAssignee,
                    decoration: const InputDecoration(
                      labelText: 'Assign to',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final memberUid in members)
                        DropdownMenuItem(
                          value: memberUid,
                          child: FutureBuilder<AppUser?>(
                            future: _getUser(memberUid),
                            builder: (_, snap) {
                              final name = snap.data?.fullName.isNotEmpty == true
                                  ? snap.data!.fullName
                                  : (memberUid == uid
                                      ? 'Me'
                                      : 'Resident (${memberUid.substring(0, 5)})');
                              return Text(
                                memberUid == uid ? '$name (You)' : name,
                              );
                            },
                          ),
                        ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedAssignee = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('Due: ${_formatDate(dueDate)}'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() => dueDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () async {
                            setModalState(() => saving = true);
                            try {
                              await _chores.addChore(
                                dormId: widget.dorm.id,
                                title: titleCtrl.text,
                                assignedTo: selectedAssignee,
                                createdBy: uid,
                                dueDate: dueDate,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } on DbException catch (e) {
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            } on FirebaseException catch (e) {
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Could not add chore: ${e.message ?? e.code}',
                                  ),
                                ),
                              );
                            } finally {
                              if (ctx.mounted) {
                                setModalState(() => saving = false);
                              }
                            }
                          },
                    child: Text(saving ? 'Saving…' : 'Add Chore'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
  }

  Future<void> _toggleDone(Chore chore, bool? value) async {
    if (value == null) return;
    try {
      await _chores.setDone(chore.id, value);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Failed to update chore')),
      );
    }
  }

  Future<void> _deleteChore(Chore chore) async {
    try {
      await _chores.deleteChore(chore.id);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Failed to delete chore')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddChoreSheet,
        icon: const Icon(Icons.add_task),
        label: const Text('Add Chore'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                for (final entry in const [
                  ('all', 'All'),
                  (ChoreStatus.pending, 'Pending'),
                  (ChoreStatus.done, 'Completed'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.$2),
                      selected: _filter == entry.$1,
                      onSelected: (_) => setState(() => _filter = entry.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Chore>>(
              stream: _chores.watchByDorm(widget.dorm.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Could not load chores:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                var items = snapshot.data ?? [];
                if (_filter != 'all') {
                  items = items.where((c) => c.status == _filter).toList();
                }

                if (items.isEmpty) {
                  return const Center(
                    child: Text('No chores here yet. Tap "Add Chore" to create one.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final chore = items[index];
                    final overdue = _isOverdue(chore);

                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: chore.isDone,
                          onChanged: (val) => _toggleDone(chore, val),
                        ),
                        title: Text(
                          chore.title,
                          style: TextStyle(
                            decoration: chore.isDone
                                ? TextDecoration.lineThrough
                                : null,
                            color: chore.isDone
                                ? theme.colorScheme.outline
                                : null,
                          ),
                        ),
                        subtitle: FutureBuilder<AppUser?>(
                          future: _getUser(chore.assignedTo),
                          builder: (_, userSnap) {
                            final assignee =
                                userSnap.data?.fullName.isNotEmpty == true
                                    ? userSnap.data!.fullName
                                    : 'Roommate';
                            return Text(
                              'Assigned to $assignee · Due ${_formatDate(chore.dueDate)}',
                              style: TextStyle(
                                color: overdue ? theme.colorScheme.error : null,
                              ),
                            );
                          },
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Delete chore',
                          onPressed: () => _deleteChore(chore),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}