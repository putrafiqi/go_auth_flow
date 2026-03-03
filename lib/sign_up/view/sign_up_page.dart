import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:go_auth_flow/input_form/input_form.dart';
import 'package:go_auth_flow/sign_in/sign_in.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../bloc/sign_up_bloc.dart';

part 'sign_up_page.g.dart';

@TypedGoRoute<SignUpRoute>(path: '/sign-up')
class SignUpRoute extends GoRouteData with $SignUpRoute {
  const SignUpRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => SignUpBloc(context.read<GoTrueClient>()),
      child: BlocListener<SignUpBloc, SignUpState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == FormzSubmissionStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Sign Up Failed')),
              );
          }

          if (state.status == FormzSubmissionStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Sign up successful')),
              );
          }
        },
        child: const _SignUpView(),
      ),
    );
  }
}

class _SignUpView extends StatelessWidget {
  const _SignUpView();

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
                const Text('Sign Up', style: TextStyle(fontSize: 24)),
                const SizedBox(height: 20),
                _NameInput(),
                const SizedBox(height: 10),
                _EmailInput(),
                const SizedBox(height: 10),
                _PasswordInput(),
                const SizedBox(height: 20),
                _SignUpButton(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account?'),
                    TextButton(
                      onPressed: () => SignInRoute().go(context),
                      child: const Text('Sign In'),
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
      (SignUpBloc bloc) => bloc.state.email.displayError,
    );
    return TextField(
      onChanged: (email) =>
          context.read<SignUpBloc>().add(SignUpEvent.emailChanged(email)),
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
      (SignUpBloc bloc) => bloc.state.password.displayError,
    );
    final isObscured = context.select(
      (SignUpBloc bloc) => bloc.state.obscurePassword,
    );
    return TextField(
      onChanged: (password) =>
          context.read<SignUpBloc>().add(SignUpEvent.passwordChanged(password)),
      obscureText: isObscured,
      decoration: InputDecoration(
        labelText: 'Password',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(isObscured ? Icons.visibility_off : Icons.visibility),
          onPressed: () => context.read<SignUpBloc>().add(
            const SignUpEvent.togglePasswordVisibility(),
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

class _NameInput extends StatelessWidget {
  const _NameInput();

  @override
  Widget build(BuildContext context) {
    final nameValidError = context.select(
      (SignUpBloc bloc) => bloc.state.name.displayError,
    );
    return TextField(
      onChanged: (name) =>
          context.read<SignUpBloc>().add(SignUpEvent.nameChanged(name)),
      decoration: InputDecoration(
        labelText: 'Name',
        border: const OutlineInputBorder(),
        errorText: switch (nameValidError) {
          NameValidationError.empty => 'Name cannot be empty',
          null => null,
        },
      ),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  const _SignUpButton();

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: context.select((SignUpBloc bloc) => bloc.state.isValidForm)
          ? () => context.read<SignUpBloc>().add(const SignUpEvent.submit())
          : null,
      child: const Text('Sign Up'),
    );
  }
}
