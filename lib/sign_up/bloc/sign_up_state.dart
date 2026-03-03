part of 'sign_up_bloc.dart';

@freezed
abstract class SignUpState with _$SignUpState {
  const factory SignUpState({
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    @Default(Email.pure()) Email email,
    @Default(Password.pure()) Password password,
    @Default(Name.pure()) Name name,
    @Default(true) bool obscurePassword,
    @Default(false) bool isValidForm,
    String? errorMessage,
  }) = _SignUpState;
}
