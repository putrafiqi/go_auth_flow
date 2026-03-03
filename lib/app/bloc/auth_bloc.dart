import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:go_auth_flow/app/bloc/models/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final supabase.GoTrueClient _client;
  AuthBloc(this._client) : super(_Unknown()) {
    on<_SignOut>(_onSignOut);
    on<_SubscribeToAuthChanges>(_onSubscribeToAuthChanges);
  }

  Future<void> _onSignOut(_SignOut event, Emitter<AuthState> emit) async {
    await _client.signOut();
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onSubscribeToAuthChanges(
    _SubscribeToAuthChanges event,
    Emitter<AuthState> emit,
  ) async {
    await emit.forEach(
      _client.onAuthStateChange,
      onData: (data) {
        final session = data.session;
        if (session == null) {
          return const AuthState.unauthenticated();
        } else {
          final user = session.user;
          return AuthState.authenticated(
            User(
              id: user.id,
              name: user.userMetadata?['name'] ?? '',
              email: user.email ?? '',
            ),
          );
        }
      },
    );
  }
}
