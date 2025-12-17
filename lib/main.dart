import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pomodoro/routes.dart';
import 'package:pomodoro/ui/autorization/navigation/authorization_navigation.dart';
import 'package:pomodoro/ui/main_screen/navigation/main_screen_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late StreamSubscription<User?> _authSubscription;

  @override
  void initState() {
    super.initState();
    
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((User? user) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (user != null) {
          debugPrint("User detected: ${user.email}");
          _navigatorKey.currentState?.pushNamedAndRemoveUntil(
            routeMainScreen,
            (r) => false,
          );
        } else {
          debugPrint("No user detected.");
          _navigatorKey.currentState?.pushNamedAndRemoveUntil(
            "/",
            (r) => false,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      onGenerateRoute: (settings) {
        debugPrint("Global Route: '${settings.name}'");
        Widget page;
        
        if (settings.name == "/") {
          page = const InitNavigator();
        } else if (settings.name!.startsWith(routeMainScreen)) {
          final subRoute = settings.name!.substring(routeMainScreen.length);
          page = MainScreenNavigation(route: subRoute);
        } else if (settings.name!.startsWith(routeAuthorization)) {
          final subRoute = settings.name!.substring(routeAuthorization.length);
          page = AuthorizationNavigation(route: subRoute);
        } else {
          throw Exception("Unknown route : '${settings.name}'");
        }

        return MaterialPageRoute<void>(
          builder: (context) => page,
          settings: settings,
        );
      },
    );
  }
}

class InitNavigator extends StatefulWidget {
  const InitNavigator({super.key});

  @override
  State<InitNavigator> createState() => _InitNavigatorState();
}

class _InitNavigatorState extends State<InitNavigator> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          routeAuthorization + routeChooseAuthorizationMethod,
          (r) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(),
    );
  }
}