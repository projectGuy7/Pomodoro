part of 'authorization_bloc.dart';

@immutable
sealed class AuthorizationEvent {}

class TypeInEmail extends AuthorizationEvent {
  final String email;

  TypeInEmail({required this.email});
}

class TypeInPassword extends AuthorizationEvent {
  final String password;

  TypeInPassword({required this.password});
}

class SignIn extends AuthorizationEvent {}
class SignUp extends AuthorizationEvent {}