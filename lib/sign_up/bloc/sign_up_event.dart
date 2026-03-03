part of 'sign_up_bloc.dart';

@freezed
class SignUpEvent with _$SignUpEvent {
  const factory SignUpEvent.emailChanged(String email) = _EmailChanged;
  const factory SignUpEvent.passwordChanged(String password) = _PasswordChanged;
  const factory SignUpEvent.nameChanged(String name) = _NameChanged;
  const factory SignUpEvent.togglePasswordVisibility() =
      _TogglePasswordVisibility;
  const factory SignUpEvent.submit() = _Submit;
}
