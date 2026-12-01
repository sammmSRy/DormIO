import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/firestore_paths.dart';
import '../models/dormitory.dart';
import '../models/message.dart';
import '../repositories/message_repository.dart';
import '../repositories/repositories.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({
    super.key,
    required this.conversationId,
    required this.title,
    this.dormId,
  });

  final String conversationId;
  final String title;
  final String? dormId;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _messages = MessageRepository();
  final _users = UserRepository();
  final _controller = TextEditingController();
  final Map<String, Future<AppUser?>> _userCache = {};

  Future<Dormitory?>? _dormFuture;
  bool _sending = false;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  bool get _isDormGroup => widget.conversationId.startsWith('dorm_');

  @override
  void initState() {
    super.initState();
    final dormId = widget.dormId;
    if (dormId != null && dormId.isNotEmpty) {
      _dormFuture = _fetchDorm(dormId);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<AppUser?> _getSender(String uid) =>
      _userCache.putIfAbsent(uid, () => _users.getUser(uid));

  Future<Dormitory?> _fetchDorm(String dormId) async {
    final doc = await FirebaseFirestore.instance
        .collection(FirestorePaths.dormitories)
        .doc(dormId)
        .get();
    return doc.exists ? Dormitory.fromDoc(doc) : null;
  }

  Future<void> _send() async {
    final uid = _uid;
    final text = _controller.text.trim();
    if (uid == null || text.isEmpty || _sending) return;

    _controller.clear();
    setState(() => _sending = true);

    try {
      await _messages.sendMessage(
        conversationId: widget.conversationId,
        senderId: uid,
        text: text,
      );
    } on DbException catch (e) {
      if (!mounted) return;
      _controller.text = text;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      _controller.text = text;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirmDelete(ChatMessage msg) async {
    final uid = _uid;
    if (uid == null || msg.senderId != uid) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This message will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _messages.deleteMessage(
        conversationId: widget.conversationId,
        messageId: msg.id,
        senderId: uid,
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
          content: Text(
            e.code == 'permission-denied'
                ? 'Firestore rules blocked message deletion.'
                : 'Could not delete message: ${e.message}',
          ),
        ),
      );
    }
  }

  String _formatClock(DateTime? dt) {
    if (dt == null) return 'Sending…';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title),
            if (_dormFuture != null)
              FutureBuilder<Dormitory?>(
                future: _dormFuture,
                builder: (context, snap) {
                  final name = snap.data?.name;
                  if (name == null) return const SizedBox.shrink();
                  return Text(
                    name,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ---------- Real-Time Message Stream ----------
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _messages.watchMessages(widget.conversationId),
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
                        'Unable to load chat:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                // watchMessages returns oldest -> newest; reverse for bottom-up ListView
                final items = (snapshot.data ?? []).reversed.toList();
                if (items.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Start the conversation!'),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final msg = items[index];
                    final isMe = msg.senderId == uid;
                    return _MessageBubble(
                      message: msg,
                      isMe: isMe,
                      timeLabel: _formatClock(msg.createdAt),
                      senderFuture: (!isMe && _isDormGroup)
                          ? _getSender(msg.senderId)
                          : null,
                      onLongPress: isMe ? () => _confirmDelete(msg) : null,
                    );
                  },
                );
              },
            ),
          ),

          // ---------- Message Composer ----------
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLength: 1000,
                      buildCounter: (_, {
                        required currentLength,
                        required isFocused,
                        maxLength,
                      }) =>
                          null,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Write a message…',
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                    tooltip: 'Send',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.timeLabel,
    this.senderFuture,
    this.onLongPress,
  });

  final ChatMessage message;
  final bool isMe;
  final String timeLabel;
  final Future<AppUser?>? senderFuture;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubbleColor = isMe
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final textColor = isMe
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (senderFuture != null)
                FutureBuilder<AppUser?>(
                  future: senderFuture,
                  builder: (_, snap) {
                    final rawName = snap.data?.fullName.trim() ?? '';
                    final senderName =
                        rawName.isNotEmpty ? rawName : 'Dormmate';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        senderName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    );
                  },
                ),
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
              ),
              const SizedBox(height: 4),
              Text(
                timeLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: textColor.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}