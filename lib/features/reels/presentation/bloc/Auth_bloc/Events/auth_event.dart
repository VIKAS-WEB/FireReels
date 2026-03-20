import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

// 1. Login Event
class LoginRequestedEvent extends AuthEvent {
  final String email;
  final String password;
  const LoginRequestedEvent(this.email, this.password);
}

// 2. SignUp Event
class SignUpRequestedEvent extends AuthEvent {
  final String email;
  final String password;
  final String username;
  const SignUpRequestedEvent(this.email, this.password, this.username);
}

// 3. Logout Event
class LogoutRequestedEvent extends AuthEvent {}