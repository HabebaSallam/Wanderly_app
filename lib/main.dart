import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'services/presence_service.dart';
import 'services/user_identity.dart';

import 'screens/start_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'state/favorites_cubit.dart';
import 'state/theme_controller.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (UserIdentity.isSignedUp()) {
    PresenceService.start();
  }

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

  static const Color seed = Color.fromARGB(255, 1, 57, 24);

  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      theme: ThemeData(

        colorSchemeSeed: seed,

      ),

      darkTheme: ThemeData(

        colorSchemeSeed: seed,

        brightness: Brightness.dark,

      ),

      themeMode: context.watch<ThemeController>().mode,

      debugShowCheckedModeBanner: false,

      home: const StartScreen(),

    );

  }

}
