import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:provider/provider.dart';

import 'auth_screen.dart';
import 'fade_slide_route.dart';
import '../state/theme_controller.dart';

class StartScreen extends StatefulWidget {

  const StartScreen({super.key});

  @override

  State<StartScreen> createState() => _StartScreenState();

}

class _StartScreenState extends State<StartScreen> with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  late final Animation<double> _logoScale;

  late final Animation<double> _textFade;

  late final Animation<Offset> _textSlide;

  late final Animation<double> _buttonFade;

  @override

  void initState() {

    super.initState();

    _controller = AnimationController(

      vsync: this,

      duration: const Duration(milliseconds: 1400),

    );

    _logoScale = CurvedAnimation(

      parent: _controller,

      curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),

    );

    _textFade = CurvedAnimation(

      parent: _controller,

      curve: const Interval(0.3, 0.7, curve: Curves.easeOut),

    );

    _textSlide = Tween<Offset>(

      begin: const Offset(0, 0.4),

      end: Offset.zero,

    ).animate(_textFade);

    _buttonFade = CurvedAnimation(

      parent: _controller,

      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),

    );

    _controller.forward();

  }

  @override

  void dispose() {

    _controller.dispose();

    super.dispose();

  }

  @override

  Widget build(BuildContext context){

    final colors = Theme.of(context).colorScheme;

    return Scaffold(

      backgroundColor: colors.primary,

      body: Center(

        child: Column(

          mainAxisSize: MainAxisSize.min,

          children: [

            ScaleTransition(

              scale: _logoScale,

              child: CircleAvatar(

                radius: 42,

                backgroundColor: const Color.fromARGB(255, 214, 68, 6),

                child: Icon(Icons.terrain, size:44),

              ),

            ),

            const SizedBox(height: 16),

            FadeTransition(

              opacity: _textFade,

              child: SlideTransition(

                position: _textSlide,

                child: Column(

                  children: [

                    Text('Wanderly',

                      style: TextStyle(

                        fontSize: 32,

                        fontWeight: FontWeight.bold,

                        color: colors.onPrimary,

                      ),

                    ),

                    Text('Explore the world, one city at a time.',

                      style: TextStyle(

                        fontSize: 16,

                        color: colors.onPrimary,

                      ),

                    ),

                  ],

                ),

              ),

            ),

            const SizedBox(height: 32),

            FadeTransition(

              opacity: _buttonFade,

              child: Column(

                children: [

                  ElevatedButton(

                    onPressed: () {

                      if (FirebaseAuth.instance.currentUser == null) {

                        Navigator.push(

                          context,

                          FadeSlideRoute(builder: (context) => const AuthScreen()),

                        );

                      } else {

                        openAfterAuth(context, replace: false);

                      }

                    },

                    child: const Text('Start Exploring'),

                  ),

                  const SizedBox(height: 16),

                  TextButton(

                    onPressed: () => context.read<ThemeController>().toggle(),

                    child: Text('Toggle Theme',

                      style: TextStyle(

                          color: colors.onPrimary),),

                  ),

                ],

              ),

            ),

          ],

        ),

      ),

    );

  }

}
