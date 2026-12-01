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

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddChoreSheet(
        dormId: widget.dorm.id,
        creatorUid: uid,
        memberIds: _memberIds,
        getUser: _getUser,
        formatDate: _formatDate,
      ),
    );

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chore added!')),
      );
    }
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
                    child: Text(
                      'No chores here yet. Tap "Add Chore" to create one.',
                    ),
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

class _AddChoreSheet extends StatefulWidget {
  const _AddChoreSheet({
    required this.dormId,
    required this.creatorUid,
    required this.memberIds,
    required this.getUser,
    required this.formatDate,
  });

  final String dormId;
  final String creatorUid;
  final List<String> memberIds;
  final Future<AppUser?> Function(String uid) getUser;
  final String Function(DateTime? dt) formatDate;

  @override
  State<_AddChoreSheet> createState() => _AddChoreSheetState();
}

class _AddChoreSheetState extends State<_AddChoreSheet> {
  final _chores = ChoreRepository();
  final _titleCtrl = TextEditingController();

  late String _selectedAssignee;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  bool _saving = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    final members = widget.memberIds;
    _selectedAssignee = members.contains(widget.creatorUid)
        ? widget.creatorUid
        : (members.isNotEmpty ? members.first : widget.creatorUid);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    if (_saving || _closing) return;
    setState(() => _saving = true);

    try {
      await _chores.addChore(
        dormId: widget.dormId,
        title: _titleCtrl.text,
        assignedTo: _selectedAssignee,
        createdBy: widget.creatorUid,
        dueDate: _dueDate,
      );
      if (!mounted) return;
      _closing = true;
      FocusScope.of(context).unfocus();
      Navigator.pop(context, true);
    } on DbException catch (e) {
      _showError(e.message);
    } on FirebaseException catch (e) {
      _showError('Could not add chore: ${e.message ?? e.code}');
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Assign a Chore',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              enabled: !_saving,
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
              initialValue: _selectedAssignee,
              decoration: const InputDecoration(
                labelText: 'Assign to',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final memberUid in widget.memberIds)
                  DropdownMenuItem(
                    value: memberUid,
                    child: FutureBuilder<AppUser?>(
                      future: widget.getUser(memberUid),
                      builder: (_, snap) {
                        final name = snap.data?.fullName.isNotEmpty == true
                            ? snap.data!.fullName
                            : (memberUid == widget.creatorUid
                                ? 'Me'
                                : 'Resident (${memberUid.substring(0, 5)})');
                        return Text(
                          memberUid == widget.creatorUid
                              ? '$name (You)'
                              : name,
                        );
                      },
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (val) {
                      if (val != null) {
                        setState(() => _selectedAssignee = val);
                      }
                    },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Due: ${widget.formatDate(_dueDate)}'),
              onPressed: _saving
                  ? null
                  : () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null && mounted) {
                        setState(() => _dueDate = picked);
                      }
                    },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Saving…' : 'Add Chore'),
            ),
          ],
        ),
      ),
    );
  }
}