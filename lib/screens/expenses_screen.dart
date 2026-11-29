import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';

class ExpensesScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const ExpensesScreen({super.key, this.onNavigateTab});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedMonth = 'Oct 2024';
  String _selectedChannel = 'Direct Bank';
  bool _showAllTransactions = false;

  void _openAddExpenseSheet(DormioAppState state) {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String category = 'GROCERIES';
    int splitWays = 4;
    String? validationError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DormioColors.primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final parsedAmount = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
            final perPerson = splitWays > 0 ? parsedAmount / splitWays : 0.0;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Add Shared Expense', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    onChanged: (_) {
                      if (validationError != null) {
                        setModalState(() => validationError = null);
                      }
                    },
                    decoration: const InputDecoration(hintText: 'Expense name (e.g., Water Jugs)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) {
                      setModalState(() {
                        if (validationError != null) validationError = null;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Total amount in ₱',
                      prefixIcon: Icon(Icons.payments_outlined, color: DormioColors.mutedText),
                    ),
                  ),
                  if (validationError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      validationError!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['RENT', 'UTILITIES', 'GROCERIES', 'INTERNET'].map((cat) {
                      final active = category == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: active,
                        selectedColor: DormioColors.primaryAccent,
                        labelStyle: TextStyle(
                          color: active ? DormioColors.white : DormioColors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setModalState(() => category = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text('Split between', style: Theme.of(context).textTheme.bodyMedium),
                      ),
                      Row(
                        children: [2, 3, 4].map((n) {
                          final active = splitWays == n;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              label: Text('$n ways'),
                              selected: active,
                              onSelected: (_) => setModalState(() => splitWays = n),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: DormioColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Each share: ₱${perPerson.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: DormioColors.darkOlive),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) {
                          setModalState(() => validationError = 'Please enter an expense description.');
                          return;
                        }
                        if (parsedAmount <= 0) {
                          setModalState(() => validationError = 'Enter a valid amount greater than ₱0.');
                          return;
                        }
                        state.addExpense(
                          title: title,
                          category: category,
                          amount: parsedAmount,
                          splitWays: splitWays,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added "$title" (₱${parsedAmount.toStringAsFixed(2)}).')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DormioColors.darkOlive,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Save & Split Expense', style: TextStyle(fontWeight: FontWeight.w600)),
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

  void _settleAllBalances(DormioAppState state) {
    final pending = state.pendingSettlementTotal;
    state.settleAllBalances();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pending > 0
              ? 'Settled ₱${pending.toStringAsFixed(2)} via $_selectedChannel.'
              : 'All household balances are already settled.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final total = state.totalPool;
    final fairShare = state.fairShare;
    final netPosition = state.netPosition;
    final members = state.members;
    final categories = state.categories;
    final transactions = state.transactions;

    final wholePart = total.floor().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    final decimalPart = ((total - total.floor()) * 100).round().toString().padLeft(2, '0');
    final visibleTx = _showAllTransactions ? transactions : transactions.take(3).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DormioTopAppHeader(
              title: 'Expenses',
              onProfileTap: () => widget.onNavigateTab?.call(4),
            ),
            if (state.isLoading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(
                minHeight: 3,
                color: DormioColors.primaryAccent,
                backgroundColor: DormioColors.secondaryBackground,
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.home_outlined, size: 15, color: DormioColors.mutedText),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    state.currentDormUnit.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: DormioColors.mutedText,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Shared Expenses',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: DormioColors.secondaryBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedMonth,
                      isDense: true,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DormioColors.text),
                      items: const [
                        DropdownMenuItem(value: 'Oct 2024', child: Text('Oct 2024')),
                        DropdownMenuItem(value: 'Nov 2024', child: Text('Nov 2024')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMonth = val);
                      },
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 42,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => _openAddExpenseSheet(state),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: DormioColors.darkOlive,
                      foregroundColor: DormioColors.white,
                      shape: const CircleBorder(),
                      elevation: 0,
                    ),
                    child: const Icon(Icons.add, size: 22),
                  ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Pool this Month', style: Theme.of(context).textTheme.bodySmall),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: DormioColors.softSagePill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 13, color: DormioColors.darkOlive),
                            SizedBox(width: 4),
                            Text(
                              'ON TRACK',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DormioColors.darkOlive),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '₱$wholePart',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: DormioColors.text,
                            letterSpacing: -0.8,
                          ),
                        ),
                        TextSpan(
                          text: '.$decimalPart',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: DormioColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: DormioColors.secondaryBackground,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: DormioColors.primaryAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: DormioColors.softPeachPill.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'YOUR FAIR SHARE',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DormioColors.mutedText),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₱${fairShare.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: DormioColors.text),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text('1/${members.length} of household', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: DormioColors.softSagePill.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'NET POSITION',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DormioColors.mutedText),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${netPosition >= 0 ? '+' : ''}₱${netPosition.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: DormioColors.darkOlive,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                netPosition >= 0 ? 'You are owed' : 'Balance due',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.eco_outlined, size: 15, color: DormioColors.primaryAccent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'All bills split equally. Everything is calm & balanced.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Household Contributions', style: Theme.of(context).textTheme.titleMedium),
                Text('Target: ₱${fairShare.toStringAsFixed(0)}/ea', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DormioColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: members.map((m) {
                  final ratio = m.target > 0 ? (m.paid / m.target).clamp(0.0, 1.0) : 0.0;
                  final settled = m.paid >= m.target;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: DormioColors.secondaryBackground,
                              child: const Icon(Icons.person, color: DormioColors.text, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: DormioColors.text),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Paid ₱${m.paid.toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: settled ? DormioColors.softSagePill : DormioColors.softPeachPill,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                m.roleLabel,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DormioColors.text),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 5,
                            backgroundColor: DormioColors.secondaryBackground,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              settled ? DormioColors.primaryAccent : DormioColors.beige,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Category Allocation', style: Theme.of(context).textTheme.titleMedium),
                Text('${categories.length} categories', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.75,
              children: categories.entries.map((entry) {
                IconData icon;
                switch (entry.key) {
                  case 'RENT':
                    icon = Icons.home_outlined;
                    break;
                  case 'UTILITIES':
                    icon = Icons.bolt_outlined;
                    break;
                  case 'GROCERIES':
                    icon = Icons.shopping_cart_outlined;
                    break;
                  default:
                    icon = Icons.wifi;
                }
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DormioColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: DormioColors.secondaryBackground,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 18, color: DormioColors.darkOlive),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DormioColors.mutedText),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '₱${entry.value.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: DormioColors.text),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions', style: Theme.of(context).textTheme.titleMedium),
                if (transactions.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _showAllTransactions = !_showAllTransactions),
                    child: Text(
                      _showAllTransactions ? 'Show Less' : 'View All',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: DormioColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
              ),
              child: visibleTx.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          const Icon(Icons.receipt_long_outlined, size: 32, color: DormioColors.mutedText),
                          const SizedBox(height: 8),
                          Text('No shared expenses yet', style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 4),
                          Text(
                            'Tap + above to log a shared bill and split it fairly.',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: visibleTx.map((tx) {
                        final share = tx.splitCount > 0 ? tx.amount / tx.splitCount : tx.amount;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: DormioColors.secondaryBackground,
                            child: const Icon(Icons.receipt_long_outlined, color: DormioColors.darkOlive, size: 18),
                          ),
                          title: Text(
                            tx.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: DormioColors.text),
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            'Paid by ${tx.paidBy} • Split ${tx.splitCount} ways • ${tx.dateLabel}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₱${tx.amount.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: DormioColors.text),
                              ),
                              Text(
                                tx.youPaid ? 'You paid' : 'Your share: ₱${share.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DormioColors.secondaryBackground.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Settle Up Balances', style: Theme.of(context).textTheme.titleMedium),
                      const Icon(Icons.swap_horiz, color: DormioColors.mutedText),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quickly resolve pending shares through preferred channels',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['Venmo', 'Direct Bank', 'PayPal'].map((channel) {
                      final active = _selectedChannel == channel;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: channel == 'PayPal' ? 0 : 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedChannel = channel),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: active ? DormioColors.white : DormioColors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: active ? DormioColors.primaryAccent : DormioColors.beige.withValues(alpha: 0.5),
                                  width: active ? 1.5 : 1,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                channel,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DormioColors.text),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _settleAllBalances(state),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(
                        'Settle All Balances (₱${state.pendingSettlementTotal.toStringAsFixed(2)})',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}