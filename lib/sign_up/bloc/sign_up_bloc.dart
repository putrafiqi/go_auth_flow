import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:go_auth_flow/input_form/input_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'sign_up_bloc.freezed.dart';
part 'sign_up_event.dart';
part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  final GoTrueClient _client;
  SignUpBloc(this._client) : super(const SignUpState()) {
    on<_EmailChanged>(_onEmailChanged);
    on<_PasswordChanged>(_onPasswordChanged);
    on<_NameChanged>(_onNameChanged);
    on<_TogglePasswordVisibility>(_onTogglePasswordVisibility);
    on<_Submit>(_onSubmit);
  }

  void _onEmailChanged(_EmailChanged event, Emitter<SignUpState> emit) {
    final email = Email.dirty(event.email);
    emit(
      state.copyWith(
        email: email,
        isValidForm: Formz.validate([email, state.password, state.name]),
      ),
    );
  }

  void _onPasswordChanged(_PasswordChanged event, Emitter<SignUpState> emit) {
    final password = Password.dirty(event.password);
    emit(
      state.copyWith(
        password: password,
        isValidForm: Formz.validate([state.email, password, state.name]),
      ),
    );
  }

  void _onNameChanged(_NameChanged event, Emitter<SignUpState> emit) {
    final name = Name.dirty(event.name);
    emit(
      state.copyWith(
        name: name,
        isValidForm: Formz.validate([state.email, state.password, name]),
      ),
    );
  }

  void _onTogglePasswordVisibility(
    _TogglePasswordVisibility event,
    Emitter<SignUpState> emit,
  ) {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> _onSubmit(_Submit event, Emitter<SignUpState> emit) async {
    if (!state.isValidForm) return;
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    try {
      final response = await _client.signUp(
        email: state.email.value,
        password: state.password.value,
        data: {'name': state.name.value},
      );
      if (response.user != null) {
        emit(state.copyWith(status: FormzSubmissionStatus.success));
      } else {
        emit(
          state.copyWith(
            status: FormzSubmissionStatus.failure,
            errorMessage: 'Sign up failed. Please try again.',
          ),
        );
      }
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
          errorMessage: 'An unknown error occurred. Please try again.',
        ),
      );
    }
  }
}
