import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../repositories/repositories.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key, required this.dorm});

  final Dormitory dorm;

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final _expenses = ExpenseRepository();
  final _users = UserRepository();
  final Map<String, Future<AppUser?>> _userCache = {};

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  List<String> get _memberIds => <String>{
        widget.dorm.ownerId,
        ...widget.dorm.residentIds,
      }.where((id) => id.isNotEmpty).toList();

  Future<AppUser?> _getUser(String uid) =>
      _userCache.putIfAbsent(uid, () => _users.getUser(uid));

  Future<void> _openAddExpenseSheet() async {
    final uid = _uid;
    if (uid == null) return;

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddExpenseSheet(
        dormId: widget.dorm.id,
        payerUid: uid,
        memberIds: _memberIds,
        getUser: _getUser,
      ),
    );

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense added!')),
      );
    }
  }

  Future<void> _settleShare(Expense expense) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _expenses.markSettled(expense.id, uid);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Could not mark settled')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseSheet,
        icon: const Icon(Icons.receipt_long),
        label: const Text('Add Expense'),
      ),
      body: StreamBuilder<List<Expense>>(
        stream: _expenses.watchByDorm(widget.dorm.id),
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
                  'Could not load expenses:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];
          final balances = ExpenseRepository.computeBalances(items);
          final myBalance = uid == null ? 0.0 : (balances[uid] ?? 0.0);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              // ---------- Net Balance Summary Card ----------
              Card(
                color: myBalance >= 0
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        myBalance >= 0
                            ? Icons.account_balance_wallet_outlined
                            : Icons.payments_outlined,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              myBalance > 0
                                  ? 'Roommates owe you'
                                  : myBalance < 0
                                      ? 'You owe roommates'
                                      : 'All settled up',
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              '₱${myBalance.abs().toStringAsFixed(2)}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      'No shared expenses yet. Tap "Add Expense" to split a bill.',
                    ),
                  ),
                ),

              for (final expense in items) ...[
                _ExpenseCard(
                  expense: expense,
                  currentUid: uid,
                  getUser: _getUser,
                  onSettle: () => _settleShare(expense),
                  onDelete: expense.paidBy == uid
                      ? () => _expenses.deleteExpense(expense.id)
                      : null,
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AddExpenseSheet extends StatefulWidget {
  const _AddExpenseSheet({
    required this.dormId,
    required this.payerUid,
    required this.memberIds,
    required this.getUser,
  });

  final String dormId;
  final String payerUid;
  final List<String> memberIds;
  final Future<AppUser?> Function(String uid) getUser;

  @override
  State<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<_AddExpenseSheet> {
  final _expenses = ExpenseRepository();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  late final Set<String> _selectedMembers;
  bool _saving = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _selectedMembers = {...widget.memberIds};
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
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

    final amount = double.tryParse(
          _amountCtrl.text.replaceAll(',', '').trim(),
        ) ??
        0;
    setState(() => _saving = true);

    try {
      await _expenses.addExpense(
        dormId: widget.dormId,
        paidBy: widget.payerUid,
        title: _titleCtrl.text,
        amount: amount,
        splitAmong: _selectedMembers.toList(),
      );
      if (!mounted) return;
      _closing = true;
      FocusScope.of(context).unfocus();
      Navigator.pop(context, true);
    } on DbException catch (e) {
      _showError(e.message);
    } on FirebaseException catch (e) {
      _showError('Could not add expense: ${e.message ?? e.code}');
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
    final parsedAmount = double.tryParse(
          _amountCtrl.text.replaceAll(',', '').trim(),
        ) ??
        0;
    final perPerson = _selectedMembers.isEmpty
        ? 0.0
        : parsedAmount / _selectedMembers.length;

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
              'Add Shared Expense',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              enabled: !_saving,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Expense description',
                hintText: 'e.g., Meralco Bill, Drinking Water, Wi-Fi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              enabled: !_saving,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Total amount (₱)',
                prefixText: '₱ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Split equally among (${_selectedMembers.length} selected · ₱${perPerson.toStringAsFixed(2)} each):',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final memberUid in widget.memberIds)
                  FilterChip(
                    selected: _selectedMembers.contains(memberUid),
                    label: FutureBuilder<AppUser?>(
                      future: widget.getUser(memberUid),
                      builder: (_, snap) {
                        final name = snap.data?.fullName.isNotEmpty == true
                            ? snap.data!.fullName
                            : (memberUid == widget.payerUid
                                ? 'Me'
                                : 'Resident (${memberUid.substring(0, 5)})');
                        return Text(
                          memberUid == widget.payerUid ? '$name (You)' : name,
                        );
                      },
                    ),
                    onSelected: _saving
                        ? null
                        : (checked) {
                            setState(() {
                              if (checked) {
                                _selectedMembers.add(memberUid);
                              } else {
                                _selectedMembers.remove(memberUid);
                              }
                            });
                          },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Saving…' : 'Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.expense,
    required this.currentUid,
    required this.getUser,
    required this.onSettle,
    this.onDelete,
  });

  final Expense expense;
  final String? currentUid;
  final Future<AppUser?> Function(String uid) getUser;
  final VoidCallback onSettle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myShare = currentUid == null ? null : expense.shares[currentUid!];
    final iOweShare = currentUid != null &&
        myShare != null &&
        expense.paidBy != currentUid &&
        !expense.settledBy.contains(currentUid);
    final settledCount = expense.settledBy.length;
    final totalMembers = expense.splitAmong.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    expense.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '₱${expense.amount.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    tooltip: 'Delete expense',
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            FutureBuilder<AppUser?>(
              future: getUser(expense.paidBy),
              builder: (_, snap) {
                final payer = snap.data?.fullName.isNotEmpty == true
                    ? snap.data!.fullName
                    : 'Roommate';
                return Text(
                  'Paid by ${expense.paidBy == currentUid ? 'You' : payer} · '
                  '$settledCount/$totalMembers settled',
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
            if (myShare != null) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your share: ₱${myShare.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (iOweShare)
                    FilledButton.tonal(
                      onPressed: onSettle,
                      child: const Text('Mark Paid'),
                    )
                  else
                    Chip(
                      label: const Text('Settled'),
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(
                        Icons.check_circle,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}