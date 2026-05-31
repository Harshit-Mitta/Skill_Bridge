import 'package:equatable/equatable.dart';

// Events = things the user DOES that require state change
// Each user action is a separate Event class
abstract class AuthEvent extends Equatable {
  @override
  List<Object> get props => [];
}

// Fired on app start to check if user is already logged in
class CheckAuthStatusEvent extends AuthEvent {}

// Fired when user taps "Continue with Google" button
class SignInWithGoogleEvent extends AuthEvent {}

// Fired when user taps "Login" with email/password
class SignInWithEmailEvent extends AuthEvent {
  final String email;
  final String password;
  const SignInWithEmailEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

// Fired when user taps "Sign Up" with email
class RegisterWithEmailEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  const RegisterWithEmailEvent({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [name, email, password];
}

// Fired when user taps "Logout"
class SignOutEvent extends AuthEvent {}