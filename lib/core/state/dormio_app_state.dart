import 'package:flutter/material.dart';

enum ChoreStatus { pending, inProgress, completed }

class SubtaskItem {
  final String title;
  bool done;

  SubtaskItem({required this.title, this.done = false});
}

class ChoreEntry {
  final String id;
  final String title;
  final String assignee;
  final bool isMe;
  final String frequency;
  final String dueLabel;
  final int dayNumber;
  ChoreStatus status;
  final List<SubtaskItem> subtasks;
  int thanksCount;

  ChoreEntry({
    required this.id,
    required this.title,
    required this.assignee,
    required this.isMe,
    required this.frequency,
    required this.dueLabel,
    required this.dayNumber,
    required this.status,
    this.subtasks = const [],
    this.thanksCount = 0,
  });
}

class RoommateContribution {
  String name;
  String roleLabel;
  double paid;
  double target;

  RoommateContribution({
    required this.name,
    required this.roleLabel,
    required this.paid,
    required this.target,
  });
}

class ExpenseEntry {
  final String id;
  final String title;
  final String category;
  final String paidBy;
  final double amount;
  final int splitCount;
  final String dateLabel;
  final bool youPaid;

  const ExpenseEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.paidBy,
    required this.amount,
    required this.splitCount,
    required this.dateLabel,
    required this.youPaid,
  });
}

class ChatMessage {
  final String text;
  final String time;
  final bool isMe;
  final bool read;

  const ChatMessage({
    required this.text,
    required this.time,
    required this.isMe,
    this.read = true,
  });
}

class ChatThread {
  final String id;
  final String name;
  String subtitle;
  String timeLabel;
  final bool isGroup;
  final bool isOnline;
  int unreadCount;
  final List<ChatMessage> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.timeLabel,
    this.isGroup = false,
    this.isOnline = true,
    this.unreadCount = 0,
    required this.messages,
  });
}

class DormioAppState extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;

  String userName = 'Elena';
  String fullName = 'Elena Rostova';
  String email = 'elena.rostova@ust.edu.ph';
  String university = 'University of Santo Tomas';
  String campusEdition = 'Manila • UST Campus Edition';
  String areaLabel = 'España, Sampaloc, Manila';
  String currentDormUnit = 'University Tower 5, #3B';
  String currentHomeDisplay = 'Komorebi House #3B';
  String role = 'room';
  bool electricitySettled = false;

  final Set<String> savedListingIds = {'ut5'};

  final List<RoommateContribution> members = [
    RoommateContribution(name: 'Elena (You)', roleLabel: 'Settled • +₱45', paid: 355.00, target: 310.00),
    RoommateContribution(name: 'Kenji', roleLabel: '₱20 remaining', paid: 290.00, target: 310.00),
    RoommateContribution(name: 'Maya', roleLabel: 'Settled • +₱10', paid: 320.00, target: 310.00),
    RoommateContribution(name: 'Liam', roleLabel: '₱35 remaining', paid: 275.00, target: 310.00),
  ];

  final Map<String, double> categories = {
    'RENT': 800.00,
    'UTILITIES': 210.00,
    'GROCERIES': 150.00,
    'INTERNET': 80.00,
  };

  final List<ExpenseEntry> transactions = [
    const ExpenseEntry(
      id: 'e1',
      title: 'High-Speed Fiber Internet',
      category: 'INTERNET',
      paidBy: 'Elena',
      amount: 80.00,
      splitCount: 4,
      dateLabel: 'Yesterday',
      youPaid: true,
    ),
    const ExpenseEntry(
      id: 'e2',
      title: 'Organic Grocery Haul & Cleaning',
      category: 'GROCERIES',
      paidBy: 'Kenji',
      amount: 68.40,
      splitCount: 4,
      dateLabel: '3 days ago',
      youPaid: false,
    ),
    const ExpenseEntry(
      id: 'e3',
      title: 'Electricity & Heating',
      category: 'UTILITIES',
      paidBy: 'Maya',
      amount: 142.00,
      splitCount: 4,
      dateLabel: '5 days ago',
      youPaid: false,
    ),
  ];

  final List<ChoreEntry> chores = [
    ChoreEntry(
      id: 'c1',
      title: 'Deep Clean Kitchen & Range Hood',
      assignee: 'Elena (You)',
      isMe: true,
      frequency: 'Weekly',
      dueLabel: 'Due Today, 7:00 PM',
      dayNumber: 18,
      status: ChoreStatus.inProgress,
      subtasks: [
        SubtaskItem(title: 'Stovetop degreased', done: true),
        SubtaskItem(title: 'Countertops sanitized', done: true),
        SubtaskItem(title: 'Sink scrubbed', done: true),
        SubtaskItem(title: 'Filter soak & scrub', done: false),
      ],
    ),
    ChoreEntry(
      id: 'c2',
      title: 'Take Out Recycling & Composting',
      assignee: 'Kenji Sato',
      isMe: false,
      frequency: 'Bi-weekly',
      dueLabel: 'Due Today, 8:30 PM',
      dayNumber: 18,
      status: ChoreStatus.pending,
    ),
    ChoreEntry(
      id: 'c3',
      title: 'Restock Living Room Supplies & Mop',
      assignee: 'Maya Lin',
      isMe: false,
      frequency: 'Weekly',
      dueLabel: 'Friday, Oct 20',
      dayNumber: 20,
      status: ChoreStatus.pending,
    ),
    ChoreEntry(
      id: 'c4',
      title: 'Sanitize Bathroom & Towel Wash',
      assignee: 'Liam Vance',
      isMe: false,
      frequency: 'Weekly',
      dueLabel: 'Completed yesterday',
      dayNumber: 17,
      status: ChoreStatus.completed,
      thanksCount: 3,
    ),
  ];

  final List<ChatThread> threads = [
    ChatThread(
      id: 'group1',
      name: 'University Tower 5, #3B',
      subtitle: "Maya: I'll pick up the supplies!",
      timeLabel: '9:38 AM',
      isGroup: true,
      unreadCount: 2,
      messages: [
        const ChatMessage(
          text: 'Hey everyone! Running low on dish soap and paper towels.',
          time: '9:30 AM',
          isMe: false,
        ),
        const ChatMessage(
          text: "Maya: I'll pick up the supplies!",
          time: '9:38 AM',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'kenji',
      name: 'Kenji Sato',
      subtitle: 'Thanks, Elena! See you at home.',
      timeLabel: '9:45 AM',
      isOnline: true,
      unreadCount: 1,
      messages: [
        const ChatMessage(
          text: 'Hey Elena! Can we swap chores this week?',
          time: '9:41 AM',
          isMe: false,
        ),
        const ChatMessage(
          text: 'Sure! I can take out the recycling tomorrow. Can you finish the kitchen?',
          time: '9:42 AM',
          isMe: true,
        ),
        const ChatMessage(
          text: "Of course! I'll clean the range hood after class.",
          time: '9:43 AM',
          isMe: false,
        ),
        const ChatMessage(
          text: "Perfect, thank you! I'll update our chore list.",
          time: '9:44 AM',
          isMe: true,
          read: true,
        ),
        const ChatMessage(
          text: 'Thanks, Elena! See you at home.',
          time: '9:45 AM',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'maya',
      name: 'Maya Lin',
      subtitle: "Thanks! I've received your share.",
      timeLabel: 'Yesterday',
      isOnline: true,
      unreadCount: 0,
      messages: [
        const ChatMessage(
          text: 'Sent over my share for the electricity bill!',
          time: 'Yesterday',
          isMe: true,
        ),
        const ChatMessage(
          text: "Thanks! I've received your share.",
          time: 'Yesterday',
          isMe: false,
        ),
      ],
    ),
    ChatThread(
      id: 'liam',
      name: 'Liam Vance',
      subtitle: 'You: See you at dinner!',
      timeLabel: 'Tue',
      isOnline: false,
      unreadCount: 0,
      messages: [
        const ChatMessage(
          text: 'Heading back from UST library around 6 PM.',
          time: 'Tue',
          isMe: false,
        ),
        const ChatMessage(
          text: 'See you at dinner!',
          time: 'Tue',
          isMe: true,
        ),
      ],
    ),
  ];

  double get totalPool => categories.values.fold(0.0, (sum, v) => sum + v);
  double get fairShare => members.isEmpty ? 0.0 : totalPool / members.length;
  double get netPosition => members.isEmpty ? 0.0 : members.first.paid - fairShare;

  double get pendingSettlementTotal {
    double sum = 0;
    for (final m in members) {
      if (m.paid < m.target) sum += (m.target - m.paid);
    }
    return sum;
  }

  int get totalUnreadMessages => threads.fold(0, (sum, t) => sum + t.unreadCount);

  int get completedChoresCount =>
      chores.where((c) => c.status == ChoreStatus.completed).length;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    errorMessage = message;
    notifyListeners();
  }

  void _syncMemberTargetsAndLabels() {
    final share = fairShare;
    for (final m in members) {
      m.target = share;
      final diff = m.paid - m.target;
      if (diff >= 0.01) {
        m.roleLabel = 'Settled • +₱${diff.toStringAsFixed(0)}';
      } else if (diff <= -0.01) {
        m.roleLabel = '₱${diff.abs().toStringAsFixed(0)} remaining';
      } else {
        m.roleLabel = 'Settled';
      }
    }
  }

  void setActiveUser({
    required String fullName,
    String? email,
    String role = 'room',
  }) {
    final trimmed = fullName.trim();
    if (trimmed.isNotEmpty) {
      this.fullName = trimmed;
      userName = trimmed.split(RegExp(r'\s+')).first;
      if (members.isNotEmpty) {
        members.first.name = '$userName (You)';
      }
    }
    if (email != null && email.trim().isNotEmpty) {
      this.email = email.trim();
    }
    this.role = role;
    errorMessage = null;
    notifyListeners();
  }

  void updateProfile({required String fullName, required String university}) {
    if (fullName.trim().isNotEmpty) {
      this.fullName = fullName.trim();
      userName = fullName.trim().split(RegExp(r'\s+')).first;
      if (members.isNotEmpty) {
        members.first.name = '$userName (You)';
      }
    }
    if (university.trim().isNotEmpty) {
      this.university = university.trim();
    }
    errorMessage = null;
    notifyListeners();
  }

  void toggleSavedListing(String id) {
    if (savedListingIds.contains(id)) {
      savedListingIds.remove(id);
    } else {
      savedListingIds.add(id);
    }
    notifyListeners();
  }

  void toggleElectricitySettled() {
    electricitySettled = !electricitySettled;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required String category,
    required double amount,
    required int splitWays,
  }) {
    categories[category] = (categories[category] ?? 0) + amount;
    if (members.isNotEmpty) {
      members.first.paid += amount;
    }
    transactions.insert(
      0,
      ExpenseEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        category: category,
        paidBy: userName,
        amount: amount,
        splitCount: splitWays,
        dateLabel: 'Just now',
        youPaid: true,
      ),
    );
    _syncMemberTargetsAndLabels();
    errorMessage = null;
    notifyListeners();
  }

  void settleAllBalances() {
    for (final m in members) {
      if (m.paid < m.target) {
        m.paid = m.target;
      }
      final diff = m.paid - m.target;
      m.roleLabel = diff >= 0.01 ? 'Settled • +₱${diff.toStringAsFixed(0)}' : 'Settled';
    }
    errorMessage = null;
    notifyListeners();
  }

  void addChore({
    required String title,
    required String assignee,
    required String frequency,
    required int dayNumber,
  }) {
    final normalizedUser = userName.toLowerCase();
    final normalizedAssignee = assignee.toLowerCase();
    final assignedToCurrentUser =
        normalizedAssignee.contains('(you)') || normalizedAssignee.startsWith(normalizedUser);

    chores.insert(
      0,
      ChoreEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        assignee: assignee,
        isMe: assignedToCurrentUser,
        frequency: frequency,
        dueLabel: 'Due Oct $dayNumber, 8:00 PM',
        dayNumber: dayNumber,
        status: ChoreStatus.pending,
      ),
    );
    errorMessage = null;
    notifyListeners();
  }

  void toggleSubtask(ChoreEntry chore, SubtaskItem sub) {
    sub.done = !sub.done;
    if (chore.subtasks.isNotEmpty && chore.subtasks.every((s) => s.done)) {
      chore.status = ChoreStatus.completed;
    } else {
      chore.status = ChoreStatus.inProgress;
    }
    notifyListeners();
  }

  void markChoreCompleted(ChoreEntry chore) {
    chore.status = ChoreStatus.completed;
    for (final s in chore.subtasks) {
      s.done = true;
    }
    notifyListeners();
  }

  void incrementChoreThanks(ChoreEntry chore) {
    chore.thanksCount++;
    notifyListeners();
  }

  void markThreadRead(ChatThread thread) {
    thread.unreadCount = 0;
    notifyListeners();
  }

  void sendMessageToThread(ChatThread thread, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    thread.messages.add(
      ChatMessage(
        text: clean,
        time: 'Just now',
        isMe: true,
        read: true,
      ),
    );
    thread.subtitle = 'You: $clean';
    thread.timeLabel = 'Just now';
    notifyListeners();
  }
}

class DormioStateScope extends InheritedNotifier<DormioAppState> {
  const DormioStateScope({
    super.key,
    required DormioAppState state,
    required super.child,
  }) : super(notifier: state);

  static DormioAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DormioStateScope>();
    assert(scope != null, 'DormioStateScope not found in widget tree');
    return scope!.notifier!;
  }
}