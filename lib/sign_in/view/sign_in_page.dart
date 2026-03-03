import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:go_auth_flow/input_form/input_form.dart';
import 'package:go_auth_flow/sign_up/sign_up.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../bloc/sign_in_bloc.dart';

part 'sign_in_page.g.dart';

@TypedGoRoute<SignInRoute>(path: '/sign-in')
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => SignInBloc(context.read<GoTrueClient>()),
      child: BlocListener<SignInBloc, SignInState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == FormzSubmissionStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Sign in failed')),
              );
          }

          if (state.status == FormzSubmissionStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Sign in successful')),
              );
          }
        },
        child: const _SignInView(),
      ),
    );
  }
}

class _SignInView extends StatelessWidget {
  const _SignInView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Sign In', style: TextStyle(fontSize: 24)),
                const SizedBox(height: 20),
                _EmailInput(),
                const SizedBox(height: 10),
                _PasswordInput(),
                const SizedBox(height: 20),
                _SignInButton(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Don\'t have an account?'),
                    TextButton(
                      onPressed: () => SignUpRoute().go(context),
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailInput extends StatelessWidget {
  const _EmailInput();

  @override
  Widget build(BuildContext context) {
    final emailValidError = context.select(
      (SignInBloc bloc) => bloc.state.email.displayError,
    );
    return TextField(
      onChanged: (email) =>
          context.read<SignInBloc>().add(SignInEvent.emailChanged(email)),
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email',
        border: OutlineInputBorder(),
        errorText: switch (emailValidError) {
          EmailValidationError.empty => 'Email cannot be empty',
          EmailValidationError.invalid => 'Invalid email format',
          null => null,
        },
      ),
    );
  }
}

class _PasswordInput extends StatelessWidget {
  const _PasswordInput();

  @override
  Widget build(BuildContext context) {
    final passwordValidError = context.select(
      (SignInBloc bloc) => bloc.state.password.displayError,
    );
    final isObscured = context.select(
      (SignInBloc bloc) => bloc.state.obscurePassword,
    );
    return TextField(
      onChanged: (password) =>
          context.read<SignInBloc>().add(SignInEvent.passwordChanged(password)),
      obscureText: isObscured,
      decoration: InputDecoration(
        labelText: 'Password',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(isObscured ? Icons.visibility_off : Icons.visibility),
          onPressed: () => context.read<SignInBloc>().add(
            const SignInEvent.togglePasswordVisibility(),
          ),
        ),
        errorText: switch (passwordValidError) {
          PasswordValidationError.empty => 'Password cannot be empty',
          PasswordValidationError.tooShort =>
            'Password must be at least 6 characters',
          null => null,
        },
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  const _SignInButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: context.select((SignInBloc bloc) => bloc.state.isValidForm)
          ? () => context.read<SignInBloc>().add(const SignInEvent.submit())
          : null,
      child: const Text('Sign In'),
    );
  }
}
