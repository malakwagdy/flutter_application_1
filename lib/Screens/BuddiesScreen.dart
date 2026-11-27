import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/last_seen.dart';

class BuddiesScreen extends StatelessWidget {
  BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String myId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Buddies')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load buddies.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No travelers yet'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) => BuddyTile(
              id: docs[index].id,
              name: docs[index].data()['name'] ?? '',
              travelStyle: docs[index].data()['travelStyle'] ?? '',
              isMe: docs[index].id == myId,
            ),
          );
        },
      ),
    );
  }
}

class BuddyTile extends StatelessWidget {
  final String id;
  final String name;
  final String travelStyle;
  final bool isMe;

  const BuddyTile({
    super.key,
    required this.id,
    required this.name,
    required this.travelStyle,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        final status = value is Map ? value : null; // no node
        final online = status?['state'] == 'online';
        final last = status?['lastSeen'];
        final String text;
        if (status == null) {
          text = 'never seen';
        } else if (online) {
          text = 'Online';
        } else {
          text = 'Last seen ${lastSeenText(last is int ? last : null)}';
        }
        return ListTile(
          leading: Icon(
            Icons.circle,
            size: 14,
            color: online ? Colors.green : Colors.grey,
          ),
          title: Text(isMe ? '$name (you)' : name),
          subtitle: Text('$travelStyle · $text'),
        );
      },
    );
  }
}
