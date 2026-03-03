import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_auth_flow/home/home.dart';
import 'package:go_auth_flow/sign_in/sign_in.dart';
import 'package:go_auth_flow/sign_up/sign_up.dart';
import 'package:go_router/go_router.dart';

import '../bloc/auth_bloc.dart';

abstract class AppRouter {
  static GoRouter router(BuildContext context) {
    return GoRouter(
      debugLogDiagnostics: true,
      initialLocation: '/',
      routes: [$homeRoute, $signInRoute, $signUpRoute],
      redirect: (context, state) {
        final authState = context.read<AuthBloc>().state;

        final isAuthenticated = authState.maybeWhen(
          authenticated: (_) => true,
          orElse: () => false,
        );

        final isOnSignInPage =
            state.matchedLocation == const SignInRoute().location;

        final isOnSignUpPage =
            state.matchedLocation == const SignUpRoute().location;

        if (!isAuthenticated && !isOnSignInPage && !isOnSignUpPage) {
          return const SignInRoute().location;
        } else if (isAuthenticated && isOnSignInPage ||
            isAuthenticated && isOnSignUpPage) {
          return const HomeRoute().location;
        }
        return null;
      },
      refreshListenable: GoRouterRefreshStream(context.read<AuthBloc>().stream),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  /// A ChangeNotifier that listens to a Stream and notifies listeners on new events.
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((event) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
