import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  static DatabaseReference? _ref;
  static StreamSubscription<DatabaseEvent>? _connSub;

  static Map<String, Object> _status(String state) => {
    'state': state,
    'lastSeen': ServerValue.timestamp,
  };

  static void start() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _ref = FirebaseDatabase.instance.ref('status/$uid');
    _connSub?.cancel();
    _connSub = FirebaseDatabase.instance.ref('.info/connected').onValue.listen((
      event,
    ) async {
      if (event.snapshot.value != true) return;
      await _ref?.onDisconnect().set(_status('offline'));
      await _ref?.set(_status('online'));
    });
  }

  static Future<void> setOnline() async {
    await _ref?.set(_status('online'));
  }

  static Future<void> setOffline() async {
    await _ref?.set(_status('offline'));
  }

  static Future<void> stop() async {
    await _connSub?.cancel();
    _connSub = null;
    await _ref?.onDisconnect().cancel();
    await setOffline();
    _ref = null;
  }
}
