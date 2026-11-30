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

    final members = _memberIds;
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final selectedMembers = <String>{...members};
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final parsedAmount = double.tryParse(
                  amountCtrl.text.replaceAll(',', '').trim(),
                ) ??
                0;
            final perPerson = selectedMembers.isEmpty
                ? 0.0
                : parsedAmount / selectedMembers.length;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Add Shared Expense',
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Expense description',
                        hintText: 'e.g., Meralco Bill, Drinking Water, Wi-Fi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Total amount (₱)',
                        prefixText: '₱ ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Split equally among (${selectedMembers.length} selected · ₱${perPerson.toStringAsFixed(2)} each):',
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final memberUid in members)
                          FilterChip(
                            selected: selectedMembers.contains(memberUid),
                            label: FutureBuilder<AppUser?>(
                              future: _getUser(memberUid),
                              builder: (_, snap) {
                                final name =
                                    snap.data?.fullName.isNotEmpty == true
                                        ? snap.data!.fullName
                                        : (memberUid == uid
                                            ? 'Me'
                                            : 'Resident (${memberUid.substring(0, 5)})');
                                return Text(
                                  memberUid == uid ? '$name (You)' : name,
                                );
                              },
                            ),
                            onSelected: (checked) {
                              setModalState(() {
                                if (checked) {
                                  selectedMembers.add(memberUid);
                                } else {
                                  selectedMembers.remove(memberUid);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final amount = double.tryParse(
                                    amountCtrl.text.replaceAll(',', '').trim(),
                                  ) ??
                                  0;
                              setModalState(() => saving = true);
                              try {
                                await _expenses.addExpense(
                                  dormId: widget.dorm.id,
                                  paidBy: uid,
                                  title: titleCtrl.text,
                                  amount: amount,
                                  splitAmong: selectedMembers.toList(),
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
                                      'Could not add expense: ${e.message ?? e.code}',
                                    ),
                                  ),
                                );
                              } finally {
                                if (ctx.mounted) {
                                  setModalState(() => saving = false);
                                }
                              }
                            },
                      child: Text(saving ? 'Saving…' : 'Save Expense'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    amountCtrl.dispose();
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
    final myShare =
        currentUid == null ? null : expense.shares[currentUid!];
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