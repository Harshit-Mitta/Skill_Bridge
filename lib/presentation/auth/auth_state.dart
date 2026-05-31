import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';

// States = what the UI should SHOW based on what happened
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

// App just started, checking if user is logged in
class AuthInitialState extends AuthState {}

// Loading spinner — waiting for Firebase response
class AuthLoadingState extends AuthState {}

// User is logged in and ready to use the app
class AuthenticatedState extends AuthState {
  final UserModel user;
  const AuthenticatedState({required this.user});

  @override
  List<Object?> get props => [user];
}

// Not logged in — show login screen
class UnauthenticatedState extends AuthState {}

// Something went wrong — show error message
class AuthErrorState extends AuthState {
  final String message;
  const AuthErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}