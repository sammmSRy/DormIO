import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../chat/conversation_page.dart';
import '../repositories/repositories.dart';

class DormDetailPage extends StatefulWidget {
  const DormDetailPage({super.key, required this.dorm});

  final Dormitory dorm;

  @override
  State<DormDetailPage> createState() => _DormDetailPageState();
}

class _DormDetailPageState extends State<DormDetailPage> {
  final _reservations = ReservationRepository();
  final _messages = MessageRepository();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> _messageHost() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final convId = await _messages.getOrCreateConversation(
        uid,
        widget.dorm.ownerId,
        dormId: widget.dorm.id,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConversationPage(
            conversationId: convId,
            title: widget.dorm.name,
            dormId: widget.dorm.id,
          ),
        ),
      );
    } on DbException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _openReserveSheet() async {
    final uid = _uid;
    if (uid == null) return;

    DateTime moveIn = DateTime.now().add(const Duration(days: 7));
    int months = 6;
    final noteCtrl = TextEditingController();
    bool submitting = false;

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
                    'Reserve ${widget.dorm.name}',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text(
                      'Move-in: ${moveIn.year}-${moveIn.month.toString().padLeft(2, '0')}-${moveIn.day.toString().padLeft(2, '0')}',
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: moveIn,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() => moveIn = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: months,
                    decoration: const InputDecoration(
                      labelText: 'Stay duration',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final m in const [1, 3, 6, 12])
                        DropdownMenuItem(value: m, child: Text('$m month(s)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => months = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLength: 300,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Note to host (optional)',
                      hintText: 'e.g., Incoming UST student looking for a slot',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            setModalState(() => submitting = true);
                            try {
                              await _reservations.createReservation(
                                dormId: widget.dorm.id,
                                tenantId: uid,
                                moveInDate: moveIn,
                                durationMonths: months,
                                note: noteCtrl.text,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Reservation request sent!'),
                                ),
                              );
                            } on DbException catch (e) {
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            } finally {
                              if (ctx.mounted) {
                                setModalState(() => submitting = false);
                              }
                            }
                          },
                    child: Text(
                      submitting ? 'Submitting…' : 'Send Reservation Request',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dorm = widget.dorm;
    final theme = Theme.of(context);
    final isOwner = _uid == dorm.ownerId;

    return Scaffold(
      appBar: AppBar(title: Text(dorm.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Chip(
                label: Text(
                  '${PropertyType.label(dorm.propertyType)} · ${PropertyType.label(dorm.roomType)}',
                ),
              ),
              const Spacer(),
              Text(
                '₱${dorm.pricePerMonth.toStringAsFixed(0)} / mo',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('${dorm.address}, ${dorm.city}', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('${dorm.availableSlots} of ${dorm.capacity} slots available'),
          if (dorm.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('About', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(dorm.description),
          ],
          if (dorm.amenities.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Amenities', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [for (final a in dorm.amenities) Chip(label: Text(a))],
            ),
          ],
          if (dorm.houseRules.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('House Rules', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(dorm.houseRules),
          ],
        ],
      ),
      bottomNavigationBar: isOwner
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _messageHost,
                        icon: const Icon(Icons.chat_outlined),
                        label: const Text('Message Host'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            dorm.availableSlots > 0 ? _openReserveSheet : null,
                        child: Text(
                          dorm.availableSlots > 0
                              ? 'Reserve Slot'
                              : 'Full',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}