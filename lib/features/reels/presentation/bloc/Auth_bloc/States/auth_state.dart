import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

// Success State
class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);
}

// Error State
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// Logout State
class UnAuthenticated extends AuthState {}