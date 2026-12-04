import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';

class _WeekDayItem {
  final String day;
  final int num;
  final bool hasDot;

  const _WeekDayItem(this.day, this.num, this.hasDot);
}

const List<_WeekDayItem> _weekDays = [
  _WeekDayItem('MON', 16, true),
  _WeekDayItem('TUE', 17, true),
  _WeekDayItem('WED', 18, true),
  _WeekDayItem('THU', 19, true),
  _WeekDayItem('FRI', 20, true),
  _WeekDayItem('SAT', 21, false),
  _WeekDayItem('SUN', 22, true),
];

class ChoresScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const ChoresScreen({super.key, this.onNavigateTab});

  @override
  State<ChoresScreen> createState() => _ChoresScreenState();
}

class _ChoresScreenState extends State<ChoresScreen> {
  int _selectedDay = 18;
  String _statusFilter = 'All';

  void _openAddChoreModal(DormioAppState state) {
    final titleCtrl = TextEditingController();
    String assignee = '${state.userName} (You)';
    String frequency = 'Weekly';
    String? validationError;

    final assignees = [
      '${state.userName} (You)',
      'Kenji Sato',
      'Maya Lin',
      'Liam Vance',
    ];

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
                  Text('Assign New Chore', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    onChanged: (_) {
                      if (validationError != null) {
                        setModalState(() => validationError = null);
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: 'Chore title (e.g., Vacuum Common Area)',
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
                  Text(
                    'Assign to',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: assignees.map((person) {
                      final active = assignee == person;
                      return ChoiceChip(
                        label: Text(person.split(' ').first),
                        selected: active,
                        selectedColor: DormioColors.primaryAccent,
                        labelStyle: TextStyle(
                          color: active ? DormioColors.white : DormioColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setModalState(() => assignee = person),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rotation Frequency',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ['Weekly', 'Bi-weekly', 'One-time'].map((freq) {
                      final active = frequency == freq;
                      return ChoiceChip(
                        label: Text(freq),
                        selected: active,
                        selectedColor: DormioColors.darkOlive,
                        labelStyle: TextStyle(
                          color: active ? DormioColors.white : DormioColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setModalState(() => frequency = freq),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) {
                          setModalState(() => validationError = 'Please enter a chore title.');
                          return;
                        }
                        state.addChore(
                          title: title,
                          assignee: assignee,
                          frequency: frequency,
                          dayNumber: _selectedDay,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added "$title" to household chores.')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: DormioColors.darkOlive,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Add to Household Schedule', style: TextStyle(fontWeight: FontWeight.w600)),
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

  void _markCompleted(DormioAppState state, ChoreEntry chore) {
    state.markChoreCompleted(chore);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Marked "${chore.title}" as completed.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final chores = state.chores;

    final pendingCount = chores.where((c) => c.status == ChoreStatus.pending).length;
    final inProgressCount = chores.where((c) => c.status == ChoreStatus.inProgress).length;
    final completedCount = chores.where((c) => c.status == ChoreStatus.completed).length;

    final visible = chores.where((c) {
      if (_statusFilter == 'Pending' && c.status != ChoreStatus.pending) return false;
      if (_statusFilter == 'In Progress' && c.status != ChoreStatus.inProgress) return false;
      if (_statusFilter == 'Completed' && c.status != ChoreStatus.completed) return false;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DormioTopAppHeader(
              title: 'Chores',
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
            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: DormioColors.softPeachPill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: () => state.setError(null),
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 14, color: DormioColors.mutedText),
                const SizedBox(width: 6),
                Text('Oct 16 – Oct 22', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Household Chores',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _openAddChoreModal(state),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New Chore', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DormioColors.beige,
                    foregroundColor: DormioColors.text,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: DormioColors.secondaryBackground.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _weekDays.map((d) {
                  final selected = d.num == _selectedDay;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = d.num),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? DormioColors.darkOlive : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            d.day,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: selected ? DormioColors.white : DormioColors.mutedText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${d.num}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: selected ? DormioColors.white : DormioColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: d.hasDot
                                  ? (selected ? DormioColors.white : DormioColors.primaryAccent)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _StatusFilterPill(
                    label: 'All (${chores.length})',
                    active: _statusFilter == 'All',
                    onTap: () => setState(() => _statusFilter = 'All'),
                  ),
                  const SizedBox(width: 8),
                  _StatusFilterPill(
                    label: 'Pending ($pendingCount)',
                    active: _statusFilter == 'Pending',
                    onTap: () => setState(() => _statusFilter = 'Pending'),
                  ),
                  const SizedBox(width: 8),
                  _StatusFilterPill(
                    label: 'In Progress ($inProgressCount)',
                    active: _statusFilter == 'In Progress',
                    onTap: () => setState(() => _statusFilter = 'In Progress'),
                  ),
                  const SizedBox(width: 8),
                  _StatusFilterPill(
                    label: 'Completed ($completedCount)',
                    active: _statusFilter == 'Completed',
                    onTap: () => setState(() => _statusFilter = 'Completed'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DormioColors.secondaryBackground.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: DormioColors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.sync, size: 18, color: DormioColors.darkOlive),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AUTOMATED FAIRNESS CYCLE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: DormioColors.mutedText,
                          ),
                        ),
                        Text(
                          'Next rotation unlocks Sunday midnight',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.info_outline, size: 18, color: DormioColors.mutedText),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: DormioColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.checklist_rtl, size: 36, color: DormioColors.mutedText),
                    const SizedBox(height: 10),
                    Text(
                      _statusFilter == 'All'
                          ? 'No household chores yet'
                          : 'No $_statusFilter chores right now',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Assign a task to your flatmates or switch filters.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (_statusFilter != 'All')
                          OutlinedButton(
                            onPressed: () => setState(() => _statusFilter = 'All'),
                            child: const Text('Show All'),
                          ),
                        ElevatedButton(
                          onPressed: () => _openAddChoreModal(state),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DormioColors.darkOlive,
                            foregroundColor: DormioColors.white,
                          ),
                          child: const Text('Add Chore'),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              ...visible.map((chore) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ChoreCard(
                      chore: chore,
                      onToggleSubtask: (sub) => state.toggleSubtask(chore, sub),
                      onMarkDone: () => _markCompleted(state, chore),
                      onSendThanks: () => state.incrementChoreThanks(chore),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _StatusFilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _StatusFilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? DormioColors.darkOlive : DormioColors.secondaryBackground,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? DormioColors.white : DormioColors.text,
          ),
        ),
      ),
    );
  }
}

class _ChoreCard extends StatelessWidget {
  final ChoreEntry chore;
  final ValueChanged<SubtaskItem> onToggleSubtask;
  final VoidCallback onMarkDone;
  final VoidCallback onSendThanks;

  const _ChoreCard({
    required this.chore,
    required this.onToggleSubtask,
    required this.onMarkDone,
    required this.onSendThanks,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = chore.status == ChoreStatus.completed;
    final isInProgress = chore.status == ChoreStatus.inProgress;
    final doneSubs = chore.subtasks.where((s) => s.done).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCompleted ? DormioColors.secondaryBackground.withValues(alpha: 0.45) : DormioColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: DormioColors.secondaryBackground,
                child: const Icon(Icons.person, color: DormioColors.text, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${chore.assignee} • ${chore.frequency}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      chore.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isCompleted ? DormioColors.mutedText : DormioColors.text,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isInProgress
                      ? DormioColors.darkOlive
                      : isCompleted
                          ? DormioColors.secondaryBackground
                          : DormioColors.softSagePill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isInProgress
                      ? 'In Progress'
                      : isCompleted
                          ? '✓ Completed'
                          : 'Pending',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isInProgress ? DormioColors.white : DormioColors.text,
                  ),
                ),
              ),
            ],
          ),
          if (chore.subtasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DormioColors.primaryBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtasks progress', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                      Text(
                        '$doneSubs of ${chore.subtasks.length} done',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DormioColors.text),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: doneSubs / chore.subtasks.length,
                      minHeight: 5,
                      backgroundColor: DormioColors.beige.withValues(alpha: 0.5),
                      valueColor: const AlwaysStoppedAnimation<Color>(DormioColors.primaryAccent),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: chore.subtasks.map((sub) {
                      return GestureDetector(
                        onTap: () => onToggleSubtask(sub),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              sub.done ? Icons.check_circle_outline : Icons.radio_button_unchecked,
                              size: 16,
                              color: sub.done ? DormioColors.primaryAccent : DormioColors.mutedText,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              sub.title,
                              style: TextStyle(
                                fontSize: 12,
                                color: sub.done ? DormioColors.mutedText : DormioColors.text,
                                decoration: sub.done ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (!isCompleted && chore.status == ChoreStatus.pending && chore.isMe)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onMarkDone,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Mark My Chore as Done', style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DormioColors.darkOlive,
                  foregroundColor: DormioColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            )
          else if (!isCompleted)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        isInProgress ? Icons.access_time : Icons.calendar_today_outlined,
                        size: 14,
                        color: isInProgress ? Colors.redAccent : DormioColors.mutedText,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          chore.dueLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isInProgress ? Colors.redAccent : DormioColors.mutedText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onMarkDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DormioColors.beige,
                    foregroundColor: DormioColors.text,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Mark as Done', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 15, color: DormioColors.mutedText),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          chore.dueLabel,
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onSendThanks,
                  child: Row(
                    children: [
                      const Icon(Icons.thumb_up_alt_outlined, size: 14, color: DormioColors.mutedText),
                      const SizedBox(width: 4),
                      Text(
                        '${chore.thanksCount} thanks',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}