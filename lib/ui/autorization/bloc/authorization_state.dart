part of 'authorization_bloc.dart';

@immutable
sealed class AuthorizationState {}

final class AuthorizationInitial extends AuthorizationState {
  final String email;
  final String password;

  AuthorizationInitial({required this.email, required this.password});

  AuthorizationInitial copy({String? email, String? password}) {
    return AuthorizationInitial(email: email ?? this.email, password: password ?? this.password);
  }
}

final class AuthorizationSuccessful extends AuthorizationState {}

final class Loading extends AuthorizationState {}