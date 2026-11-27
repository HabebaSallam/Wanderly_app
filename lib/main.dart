import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'services/presence_service.dart';
import 'services/user_identity.dart';
import 'package:lab2_mobileprogramming/screens/signup_screen.dart';

import 'screens/start_screen.dart';

import 'package:go_router/go_router.dart';

import 'screens/destinations_screen.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (UserIdentity.isSignedUp()) {
    PresenceService.start();
  }

  runApp(const WanderlyApp());

}

class WanderlyApp extends StatefulWidget {

  const WanderlyApp({super.key});


  @override

  State<WanderlyApp> createState() => _WanderlyAppState();

}

class _WanderlyAppState extends State<WanderlyApp> with WidgetsBindingObserver {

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

    print('App lifecycle state: $state');

    if (state == AppLifecycleState.resumed) {

      PresenceService.setOnline();

    } else if (state == AppLifecycleState.paused) {

      PresenceService.setOffline();

    }

  }

  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {

    setState(() {

      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    });

  }

  static const Color seed = Color.fromARGB(255, 1, 57, 24);

  @override

  Widget build(BuildContext context) {

    return MaterialApp.router(

      theme: ThemeData(

        colorSchemeSeed: seed,

      ),

      darkTheme: ThemeData(

        colorSchemeSeed: seed,

        brightness: Brightness.dark,

      ),

      themeMode: _themeMode,

      debugShowCheckedModeBanner: false,

      routerConfig: GoRouter(

        routes: [

          GoRoute(

            path: '/',

            builder: (context, state) => StartScreen(onThemeToggle: _toggleTheme, name: '',),

          ),

          GoRoute(

            path: '/destinations',

            builder: (context, state) => const DestinationsScreen(),

          ),

          GoRoute(
            path: '/signup',

            builder: (context, state) => const SignUpScreen(),

          ),

        ],

      ),

    );

  }

}
