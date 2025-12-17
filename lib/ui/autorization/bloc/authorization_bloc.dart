import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

part 'authorization_event.dart';
part 'authorization_state.dart';

class AuthorizationBloc extends Bloc<AuthorizationEvent, AuthorizationState> {
  AuthorizationBloc() : super(AuthorizationInitial(email: "", password: "")) {
    on<AuthorizationEvent>((event, emit) {
      switch(event){
        case TypeInEmail():
          emit((state as AuthorizationInitial).copy(email: event.email));
        case TypeInPassword():
          emit((state as AuthorizationInitial).copy(password: event.password));
        case SignIn():
          final emailPasswordState = (state as AuthorizationInitial);
          logIn(emailPasswordState.email, emailPasswordState.password);
        case SignUp():
          final emailPasswordState = (state as AuthorizationInitial);
          signUp(emailPasswordState.email, emailPasswordState.password);
      }
    });
  }

  Future<void> signUp(String email, String password) async {
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logIn(String email, String password) async {
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password
    );
  }
}
