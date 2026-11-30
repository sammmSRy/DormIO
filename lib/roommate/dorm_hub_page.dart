import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/firestore_paths.dart';
import '../repositories/repositories.dart';
import 'chores_page.dart';
import 'expenses_page.dart';

class DormHubPage extends StatefulWidget {
  const DormHubPage({super.key});

  @override
  State<DormHubPage> createState() => _DormHubPageState();
}

class _DormHubPageState extends State<DormHubPage> {
  String? _selectedDormId;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<List<Dormitory>> _loadMyDorms(String uid) async {
    final col = FirebaseFirestore.instance.collection(FirestorePaths.dormitories);
    final results = await Future.wait([
      col.where('residentIds', arrayContains: uid).get(),
      col.where('ownerId', isEqualTo: uid).get(),
    ]);

    final byId = <String, Dormitory>{};
    for (final snap in results) {
      for (final doc in snap.docs) {
        byId[doc.id] = Dormitory.fromDoc(doc);
      }
    }
    return byId.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to access your dorm hub.')),
      );
    }

    return FutureBuilder<List<Dormitory>>(
      future: _loadMyDorms(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Dorm')),
            body: Center(child: Text('Error loading dorm: ${snapshot.error}')),
          );
        }

        final dorms = snapshot.data ?? [];
        if (dorms.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Dorm')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You are not an active resident or host of a dorm yet.\n'
                  'Once a reservation is approved, your shared Chores and Expenses will appear here.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final activeDorm = dorms.firstWhere(
          (d) => d.id == _selectedDormId,
          orElse: () => dorms.first,
        );

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: dorms.length == 1
                  ? Text(activeDorm.name)
                  : DropdownButton<String>(
                      value: activeDorm.id,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final d in dorms)
                          DropdownMenuItem(value: d.id, child: Text(d.name)),
                      ],
                      onChanged: (val) => setState(() => _selectedDormId = val),
                    ),
              bottom: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.checklist), text: 'Chores'),
                  Tab(icon: Icon(Icons.receipt_long), text: 'Expenses'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                ChoresPage(dorm: activeDorm),
                ExpensesPage(dorm: activeDorm),
              ],
            ),
          ),
        );
      },
    );
  }
}