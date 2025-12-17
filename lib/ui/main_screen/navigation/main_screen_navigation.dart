import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pomodoro/routes.dart';
import 'package:pomodoro/ui/main_screen/bloc/timer_bloc/timer_bloc.dart';
import 'package:pomodoro/ui/main_screen/resources_widget.dart';
import 'package:pomodoro/ui/main_screen/timer_widget.dart';

class MainScreenNavigation extends StatefulWidget {
  final String route;

  const MainScreenNavigation({super.key, required this.route});

  @override
  State<MainScreenNavigation> createState() => _MainScreenNavigationState();
}

class _MainScreenNavigationState extends State<MainScreenNavigation> {
  final GlobalKey<NavigatorState> _innerNavKey = GlobalKey<NavigatorState>();
  
  int _currentIndex = 0;

  void _updateIndexFromRoute() {
    if (widget.route == routeResources) {
      _currentIndex = 1;
    } else {
      _currentIndex = 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _updateIndexFromRoute();
  }

  void _onTap(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });

    final targetRoute = index == 0 ? routeTimer : routeResources;
    _innerNavKey.currentState?.pushReplacementNamed(targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TimerBloc>(
          create: (context) => TimerBloc(),
        ),
      ],
      child: Scaffold(
        body: Navigator(
          key: _innerNavKey,
          initialRoute: widget.route.isEmpty ? routeTimer : widget.route,
          onGenerateRoute: (settings) {
            debugPrint("Nested Main Route: ${settings.name}");
            
            Widget page = switch (settings.name) {
              routeTimer => const TimerWidget(),
              routeResources => const ResourcesWidget(),
              _ => const Center(child: Text("Route Not Found")),
            };

            return MaterialPageRoute(
              builder: (context) => page,
              settings: settings,
            );
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTap,
          selectedItemColor: const Color(0xFF6C63FF),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time_rounded),
              label: 'Timer',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_rounded),
              label: 'Resources',
            ),
          ],
        ),
      )
    );
  }
}