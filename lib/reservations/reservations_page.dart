import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../repositories/repositories.dart';
import '../widgets/dormio_logo.dart';

class ReservationsPage extends StatefulWidget {
  const ReservationsPage({super.key});

  @override
  State<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends State<ReservationsPage> {
  final _repo = ReservationRepository();
  final _dorms = DormitoryRepository();
  final _users = UserRepository();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> _updateStatus(String reservationId, String newStatus) async {
    try {
      await _repo.hostUpdateStatus(
        reservationId: reservationId,
        newStatus: newStatus,
      );
    } on DbException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to view reservations.')),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DormioLogo(size: 28, borderRadius: 7),
              SizedBox(width: 10),
              Text('Reservations'),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'My Bookings'),
              Tab(text: 'Host Requests'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ---------- Tenant Bookings ----------
            StreamBuilder<List<Reservation>>(
              stream: _repo.watchTenantReservations(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('No reservations yet.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final r = items[index];
                    return Card(
                      child: ListTile(
                        title: FutureBuilder<Dormitory?>(
                          future: _dorms.getById(r.dormId),
                          builder: (_, snap) =>
                              Text(snap.data?.name ?? 'Dormitory'),
                        ),
                        subtitle: Text(
                          'Status: ${r.status.toUpperCase()} · ${r.durationMonths} mo',
                        ),
                        trailing: r.status == ReservationStatus.pending
                            ? TextButton(
                                onPressed: () => _repo.cancelByTenant(r.id),
                                child: const Text('Cancel'),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),

            // ---------- Host Incoming Requests ----------
            StreamBuilder<List<Reservation>>(
              stream: _repo.watchHostReservations(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(
                    child: Text('No incoming reservation requests.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final r = items[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FutureBuilder<AppUser?>(
                              future: _users.getUser(r.tenantId),
                              builder: (_, snap) => Text(
                                snap.data?.fullName ?? 'Applicant',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              'Status: ${r.status.toUpperCase()} · ${r.durationMonths} month(s)',
                            ),
                            if (r.note.isNotEmpty) Text('Note: ${r.note}'),
                            if (r.status == ReservationStatus.pending) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _updateStatus(
                                      r.id,
                                      ReservationStatus.rejected,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: () => _updateStatus(
                                      r.id,
                                      ReservationStatus.approved,
                                    ),
                                    child: const Text('Approve'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}