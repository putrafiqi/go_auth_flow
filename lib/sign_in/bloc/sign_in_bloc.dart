import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:go_auth_flow/input_form/input_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'sign_in_bloc.freezed.dart';
part 'sign_in_event.dart';
part 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  final GoTrueClient _client;

  SignInBloc(this._client) : super(const SignInState()) {
    on<_EmailChanged>(_onEmailChanged);
    on<_PasswordChanged>(_onPasswordChanged);
    on<_TogglePasswordVisibility>(_onTogglePasswordVisibility);
    on<_Submit>(_onSubmit);
  }

  void _onEmailChanged(_EmailChanged event, Emitter<SignInState> emit) {
    final email = Email.dirty(event.email);
    emit(
      state.copyWith(
        email: email,
        isValidForm: Formz.validate([email, state.password]),
      ),
    );
  }

  void _onPasswordChanged(_PasswordChanged event, Emitter<SignInState> emit) {
    final password = Password.dirty(event.password);
    emit(
      state.copyWith(
        password: password,
        isValidForm: Formz.validate([state.email, password]),
      ),
    );
  }

  void _onTogglePasswordVisibility(
    _TogglePasswordVisibility event,
    Emitter<SignInState> emit,
  ) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> _onSubmit(_Submit event, Emitter<SignInState> emit) async {
    if (!state.isValidForm) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      await _client.signInWithPassword(
        email: state.email.value,
        password: state.password.value,
      );
      emit(state.copyWith(status: FormzSubmissionStatus.success));
    } on AuthException catch (e) {
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.failure,
          errorMessage: 'An unknown error occurred',
        ),
      );
    }
  }
}
