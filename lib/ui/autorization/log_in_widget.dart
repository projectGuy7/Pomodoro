import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// Ensure your BLoC import paths are correct
import 'package:pomodoro/ui/autorization/bloc/authorization_bloc.dart';

class LogInWidget extends StatelessWidget {

  const LogInWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthorizationBloc(),
      child: _LogInForm(),
    );
  }
}

class _LogInForm extends StatelessWidget {

  const _LogInForm();

  @override
  Widget build(BuildContext context) {
    final AuthorizationBloc authBloc = BlocProvider.of<AuthorizationBloc>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log In to Account'),
      ),
      body: BlocListener<AuthorizationBloc, AuthorizationState>(
        listener: (context, state) {
          if (state is AuthorizationSuccessful) {
            // TODO
          }
        },
        child: BlocBuilder<AuthorizationBloc, AuthorizationState>(
          builder: (context, state) {
            if (state is Loading) {
              return const Center(child: CircularProgressIndicator()); 
            } else if (state is AuthorizationInitial) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      initialValue: state.email.isNotEmpty ? state.email : null,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      onChanged: (email) {
                        authBloc.add(TypeInEmail(email: email));
                      },
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      initialValue: state.password.isNotEmpty ? state.password : null,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      onChanged: (password) {
                        authBloc.add(TypeInPassword(password: password));
                      },
                    ),

                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: () {
                        authBloc.add(SignIn());
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      child: const Text('Log In'),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}