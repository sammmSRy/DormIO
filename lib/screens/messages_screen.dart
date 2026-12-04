import 'package:flutter/material.dart';
import '../core/state/dormio_app_state.dart';
import '../core/theme/dormio_theme.dart';
import '../widgets/dormio_brand_widgets.dart';

class MessagesScreen extends StatefulWidget {
  final bool showBackButton;
  final ValueChanged<int>? onNavigateTab;

  const MessagesScreen({
    super.key,
    this.showBackButton = true,
    this.onNavigateTab,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openConversation(DormioAppState state, ChatThread thread) async {
    state.markThreadRead(thread);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TenantConversationScreen(
          thread: thread,
          onNavigateTab: widget.onNavigateTab,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final allThreads = state.threads;
    final totalUnread = state.totalUnreadMessages;
    final query = _searchController.text.trim().toLowerCase();

    final visibleThreads = allThreads.where((t) {
      if (_filter == 'Unread' && t.unreadCount == 0) return false;
      if (_filter == 'Household' && !t.isGroup) return false;
      if (query.isNotEmpty &&
          !t.name.toLowerCase().contains(query) &&
          !t.subtitle.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();

    final directMembers = allThreads.where((t) => !t.isGroup).toList();
    final defaultComposeThread = directMembers.isNotEmpty
        ? directMembers.first
        : (allThreads.isNotEmpty ? allThreads.first : null);

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DormioTopAppHeader(
                title: 'Messages',
                onBack: widget.showBackButton ? () => Navigator.of(context).pop() : null,
                onProfileTap: () {
                  if (widget.onNavigateTab != null) {
                    if (widget.showBackButton && Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                    widget.onNavigateTab!(4);
                  }
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'YOUR HOUSEHOLD',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: DormioColors.mutedText,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Messages',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26),
                        ),
                        Text(
                          'A little more connected, every day.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: defaultComposeThread == null
                          ? null
                          : () => _openConversation(state, defaultComposeThread),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: DormioColors.darkOlive,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search tenants or messages',
                  prefixIcon: const Icon(Icons.search, color: DormioColors.mutedText),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18, color: DormioColors.mutedText),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: DormioColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _MessageFilterChip(
                      label: 'All',
                      active: _filter == 'All',
                      onTap: () => setState(() => _filter = 'All'),
                    ),
                    const SizedBox(width: 8),
                    _MessageFilterChip(
                      label: 'Unread ($totalUnread)',
                      active: _filter == 'Unread',
                      onTap: () => setState(() => _filter = 'Unread'),
                    ),
                    const SizedBox(width: 8),
                    _MessageFilterChip(
                      label: 'Household',
                      active: _filter == 'Household',
                      onTap: () => setState(() => _filter = 'Household'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your flatmates', style: Theme.of(context).textTheme.titleMedium),
                  Text('${directMembers.length} tenants', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: directMembers.map((member) {
                  return GestureDetector(
                    onTap: () => _openConversation(state, member),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: DormioColors.secondaryBackground,
                              child: const Icon(Icons.person, size: 28, color: DormioColors.text),
                            ),
                            if (member.isOnline)
                              Positioned(
                                right: 1,
                                bottom: 1,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: DormioColors.primaryAccent,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: DormioColors.primaryBackground, width: 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          member.name.split(' ').first,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DormioColors.text),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text('Conversations', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              if (visibleThreads.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: DormioColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: DormioColors.beige.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.chat_bubble_outline, size: 34, color: DormioColors.mutedText),
                      const SizedBox(height: 8),
                      Text(
                        _filter == 'Unread' ? 'No unread messages' : 'No matching conversations',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try clearing your search or switching back to All threads.',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _filter = 'All');
                        },
                        child: const Text('Reset Filter'),
                      ),
                    ],
                  ),
                )
              else
                ...visibleThreads.map((thread) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => _openConversation(state, thread),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: thread.isGroup
                              ? DormioColors.secondaryBackground.withValues(alpha: 0.85)
                              : DormioColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: DormioColors.beige.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            thread.isGroup
                                ? Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: DormioColors.softSagePill,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.chat_bubble_outline, color: DormioColors.darkOlive),
                                  )
                                : CircleAvatar(
                                    radius: 23,
                                    backgroundColor: DormioColors.secondaryBackground,
                                    child: const Icon(Icons.person, color: DormioColors.text),
                                  ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: DormioColors.text,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        thread.timeLabel,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          thread.subtitle,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (thread.unreadCount > 0)
                                        Container(
                                          margin: const EdgeInsets.only(left: 8),
                                          width: 22,
                                          height: 22,
                                          decoration: const BoxDecoration(
                                            color: DormioColors.darkOlive,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${thread.unreadCount}',
                                            style: const TextStyle(
                                              color: DormioColors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (thread.isGroup) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      '${state.members.length} members',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'Only your household can contact you here.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageFilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MessageFilterChip({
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

class TenantConversationScreen extends StatefulWidget {
  final ChatThread thread;
  final ValueChanged<int>? onNavigateTab;

  const TenantConversationScreen({
    super.key,
    required this.thread,
    this.onNavigateTab,
  });

  @override
  State<TenantConversationScreen> createState() => _TenantConversationScreenState();
}

class _TenantConversationScreenState extends State<TenantConversationScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendMessage(DormioAppState state) {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    state.sendMessageToThread(widget.thread, text);
    _msgController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = DormioStateScope.of(context);
    final firstName = widget.thread.name.split(' ').first;

    return Scaffold(
      backgroundColor: DormioColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            DormioTopAppHeader(
              title: 'Messages',
              onProfileTap: () {
                if (widget.onNavigateTab != null) {
                  Navigator.of(context).pop();
                  widget.onNavigateTab!(4);
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.chevron_left, size: 28, color: DormioColors.text),
                  ),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: DormioColors.secondaryBackground,
                    child: const Icon(Icons.person, color: DormioColors.text),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.thread.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            const CircleAvatar(radius: 4, backgroundColor: DormioColors.primaryAccent),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                widget.thread.isGroup
                                    ? '${state.members.length} household members'
                                    : 'Online • Your flatmate',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${state.currentDormUnit} • Verified Flatmate')),
                      );
                    },
                    icon: const Icon(Icons.info_outline, color: DormioColors.darkOlive),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DormioColors.secondaryBackground.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.home_outlined, color: DormioColors.darkOlive, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.currentDormUnit,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: DormioColors.text),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text('Your shared home', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'TODAY, OCT 18',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: widget.thread.messages.length,
                itemBuilder: (context, index) {
                  final msg = widget.thread.messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment:
                          msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!msg.isMe) ...[
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: DormioColors.secondaryBackground,
                                child: const Icon(Icons.person, size: 16, color: DormioColors.text),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                decoration: BoxDecoration(
                                  color: msg.isMe ? DormioColors.darkOlive : DormioColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: msg.isMe
                                      ? null
                                      : Border.all(color: DormioColors.beige.withValues(alpha: 0.5)),
                                ),
                                child: Text(
                                  msg.text,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: msg.isMe ? DormioColors.white : DormioColors.text,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: EdgeInsets.only(left: msg.isMe ? 0 : 38),
                          child: Text(
                            msg.isMe && msg.read ? '${msg.time} • Read' : msg.time,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: DormioColors.primaryBackground,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Attach receipt or photo')),
                      );
                    },
                    icon: const Icon(Icons.attach_file, color: DormioColors.mutedText),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      onSubmitted: (_) => _sendMessage(state),
                      decoration: InputDecoration(
                        hintText: 'Message $firstName...',
                        filled: true,
                        fillColor: DormioColors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => _sendMessage(state),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: DormioColors.darkOlive,
                        foregroundColor: DormioColors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.send_outlined, size: 19),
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