import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_auth_flow/app/app.dart';
import 'package:go_router/go_router.dart';

part 'home_page.g.dart';

@TypedGoRoute<HomeRoute>(path: '/')
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const _HomeView();
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Home Page',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            BlocSelector<AuthBloc, AuthState, User?>(
              selector: (state) => state.maybeWhen(
                authenticated: (user) => user,
                orElse: () => null,
              ),
              builder: (context, user) {
                return Text(
                  'Welcome, ${user?.email ?? 'Guest'}!',
                  style: Theme.of(context).textTheme.bodyMedium,
                );
              },
            ),
            FilledButton(
              onPressed: () {
                context.read<AuthBloc>().add(const AuthEvent.signOut());
              },
              child: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
