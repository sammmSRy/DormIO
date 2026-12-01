import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/firestore_paths.dart';
import '../models/app_user.dart';
import '../models/dormitory.dart';
import '../models/message.dart';
import '../repositories/message_repository.dart';
import '../repositories/repositories.dart';
import '../widgets/dormio_logo.dart';
import 'conversation_page.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key, this.onStartNewChat});

  /// Optional callback (e.g., opens a roommate or dorm directory picker).
  final VoidCallback? onStartNewChat;

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  final _messages = MessageRepository();
  final _users = UserRepository();
  final Map<String, Future<AppUser?>> _userCache = {};
  final Map<String, Future<Dormitory?>> _dormCache = {};

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<AppUser?> _getUser(String uid) =>
      _userCache.putIfAbsent(uid, () => _users.getUser(uid));

  Future<Dormitory?> _getDorm(String dormId) => _dormCache.putIfAbsent(
        dormId,
        () async {
          final doc = await FirebaseFirestore.instance
              .collection(FirestorePaths.dormitories)
              .doc(dormId)
              .get();
          return doc.exists ? Dormitory.fromDoc(doc) : null;
        },
      );

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final isToday =
        now.year == dt.year && now.month == dt.month && now.day == dt.day;
    if (isToday) {
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to view your messages.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DormioLogo(size: 28, borderRadius: 7),
            SizedBox(width: 10),
            Text('Messages'),
          ],
        ),
      ),
      floatingActionButton: widget.onStartNewChat == null
          ? null
          : FloatingActionButton(
              onPressed: widget.onStartNewChat,
              tooltip: 'New message',
              child: const Icon(Icons.edit_outlined),
            ),
      body: StreamBuilder<List<Conversation>>(
        stream: _messages.watchConversations(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final err = snapshot.error;
            final isMissingIndex = err is FirebaseException &&
                err.code == 'failed-precondition';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  isMissingIndex
                      ? 'Missing Firestore index for conversations (participantIds + lastMessageAt).\nRun: firebase deploy --only firestore:indexes'
                      : 'Could not load messages:\n$err',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final conversations = snapshot.data ?? [];
          if (conversations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No conversations yet',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Message a dorm host from a listing or chat with your roommates.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final conv = conversations[index];
              final isDormGroup = conv.id.startsWith('dorm_');

              if (isDormGroup &&
                  conv.dormId != null &&
                  conv.dormId!.isNotEmpty) {
                return FutureBuilder<Dormitory?>(
                  future: _getDorm(conv.dormId!),
                  builder: (context, dormSnap) {
                    final dormName = dormSnap.data?.name ?? 'Dorm Group Chat';
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.groups_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              dormName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatTime(conv.lastMessageAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dorm Group · ${conv.participantIds.length} members',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          Text(
                            conv.lastMessage.isEmpty
                                ? 'Say hello to your dormmates…'
                                : conv.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConversationPage(
                            conversationId: conv.id,
                            title: '$dormName (Group)',
                            dormId: conv.dormId,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }

              final otherIds =
                  conv.participantIds.where((id) => id != uid).toList();
              final otherUid = otherIds.isNotEmpty ? otherIds.first : uid;

              return FutureBuilder<AppUser?>(
                future: _getUser(otherUid),
                builder: (context, userSnap) {
                  final otherUser = userSnap.data;
                  final displayName = otherUser?.fullName.isNotEmpty == true
                      ? otherUser!.fullName
                      : 'DormIO User';
                  final initials = displayName.trim()[0].toUpperCase();

                  return ListTile(
                    leading: CircleAvatar(child: Text(initials)),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(conv.lastMessageAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (conv.dormId != null && conv.dormId!.isNotEmpty)
                          FutureBuilder<Dormitory?>(
                            future: _getDorm(conv.dormId!),
                            builder: (context, dormSnap) {
                              final dormName = dormSnap.data?.name;
                              if (dormName == null) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                dormName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              );
                            },
                          ),
                        Text(
                          conv.lastMessage.isEmpty
                              ? 'Say hello…'
                              : conv.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConversationPage(
                          conversationId: conv.id,
                          title: displayName,
                          dormId: conv.dormId,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}