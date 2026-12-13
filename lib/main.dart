import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/PresenceService.dart';
import 'package:flutter_application_1/state/favorites_cubit.dart';
import 'package:flutter_application_1/state/theme_controller.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'Screens/AuthScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (FirebaseAuth.instance.currentUser != null) PresenceService.start();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        BlocProvider(create: (_) => FavoritesCubit()..load()),
      ],
      child: const WanderlyApp(),
    ),
  );
}

class WanderlyApp extends StatefulWidget {
  const WanderlyApp({super.key});
  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(home: StartScreen(), debugShowCheckedModeBanner: false);
  // }

  @override
  State<StatefulWidget> createState() => _WanderlyAppState();
}

class _WanderlyAppState extends State<WanderlyApp> with WidgetsBindingObserver {
  // ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('Lifecycle: $state');
    if (state == AppLifecycleState.resumed) {
      PresenceService.setOnline();
    } else if (state == AppLifecycleState.paused) {
      PresenceService.setOffline();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: context.watch<ThemeController>().mode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: Brightness.dark,
        ),
      ),
      home: StartScreen(),
      // home: Signupscreen(),
      debugShowCheckedModeBanner: false,
    );
  }

  // void _toggleTheme() {
  //   setState(() {
  //     _themeMode = _themeMode == ThemeMode.light
  //         ? _themeMode = ThemeMode.dark
  //         : _themeMode = ThemeMode.light;
  //   });
  // }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});
  // final VoidCallback onToggleTheme;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              child: Icon(Icons.restaurant_menu, size: 50),
              radius: 35,
            ),
            Text(
              "Wanderly",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: Colors.white,
              ),
            ),
            Text("Reviews at a touch!", style: TextStyle(color: Colors.white)),
            ElevatedButton(
              onPressed: () {
                if (FirebaseAuth.instance.currentUser == null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AuthScreen()),
                  );
                } else {
                  AuthScreen.openAfterAuth(context, replace: false);
                }
              },
              child: Text("Start Exploring"),
            ),
            TextButton(
              onPressed: () => context.read<ThemeController>().toggle(),
              child: Text(
                "Toggle Theme",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
