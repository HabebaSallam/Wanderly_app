import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../data/last_seen.dart';
import 'chat_screen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Buddies'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load travelers: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text('No travelers yet'),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              return BuddyTile(
                id: doc.id,
                data: doc.data(),
                isMe: doc.id == myId,
              );
            },
          );
        },
      ),
    );
  }
}

class BuddyTile extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  final bool isMe;

  const BuddyTile({
    super.key,
    required this.id,
    required this.data,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] as String?) ?? 'Traveler';
    final travelStyle = (data['travelStyle'] as String?) ?? '';

    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        final status = presenceFor(snapshot.data?.snapshot.value);

        return ListTile(
          leading: Icon(
            Icons.circle,
            size: 14,
            color: status.online ? Colors.green : Colors.grey,
          ),
          title: Text(isMe ? '$name (you)' : name),
          subtitle: Text(travelStyle),
          trailing: Text(status.text),
          onTap: isMe
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        peerId: id,
                        peerName: name,
                      ),
                    ),
                  );
                },
        );
      },
    );
  }
}

({bool online, String text}) presenceFor(Object? value) {
  if (value is! Map) return (online: false, text: 'never seen');

  if (value['state'] == 'online') return (online: true, text: 'Online');

  final lastSeen = value['lastSeen'];
  return (
    online: false,
    text: 'Last seen ${lastSeenText(lastSeen is num ? lastSeen.toInt() : null)}',
  );
}
