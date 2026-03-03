import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../bloc/auth_bloc.dart';
import '../router/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<GoTrueClient>(
      create: (_) => Supabase.instance.client.auth,
      dispose: (value) => value.dispose(),
      child: BlocProvider(
        create: (context) =>
            AuthBloc(context.read<GoTrueClient>())
              ..add(const AuthEvent.subscribeToAuthChanges()),
        child: Builder(
          builder: (context) {
            return MaterialApp.router(routerConfig: AppRouter.router(context));
          },
        ),
      ),
    );
  }
}
