import 'package:flutter/material.dart';
import 'package:pomodoro/main.dart';
import 'package:pomodoro/routes.dart';
import 'package:pomodoro/ui/autorization/auth_selection_widget.dart';
import 'package:pomodoro/ui/autorization/log_in_widget.dart';
import 'package:pomodoro/ui/autorization/sign_up_widget.dart';

class AuthorizationNavigation extends StatelessWidget {
  final String route;

  const AuthorizationNavigation({super.key,  required this.route});
  
  @override
  Widget build(BuildContext context) {
    if(route == "") {
      return Center();
    }
    return Scaffold(
      body: Navigator(
        initialRoute: route,
        onGenerateRoute: (settings) {
          debugPrint(settings.name);
          Widget page = switch (settings.name) {
            "/" => Center(),
            routeChooseAuthorizationMethod => AuthSelectionWidget(),
            routeSignUp => SignUpWidget(),
            routeSignIn => LogInWidget(),
            _ => throw StateError('Unexpected route name: "${settings.name}"')
          };
          return MaterialPageRoute(
            builder: (context) {
              return page;
            }
          );
        },
      ),
    );
  }

  

}