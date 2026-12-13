import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Screens/SensorLabScreen.dart';
import 'package:flutter_application_1/widgets/dark_mode_tile.dart';

import '../PresenceService.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((snapshot) {
          if (!mounted) return;
          setState(() {
            profile = snapshot.data();
            loaded = true;
          });
        });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (!loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (profile == null) {
      body = Center(child: Text('No profile yet'));
    } else {
      body = ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          Text('Name: ${profile!['name']}'),
          Text('Email: ${profile!['email']}'),
          Text('Phone: ${profile!['phone']}'),
          Text('Travel Style: ${profile!['travelStyle']}'),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () async {
              PresenceService.stop();
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
            icon: Icon(Icons.logout),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SensorLabScreen()),
              );
            },
            icon: Icon(Icons.sensors),
          ),
        ],
      ),
      body: Column(
        children: [
          const DarkModeTile(),
          Expanded(child: body),
        ],
      ),
    );
  }
}
