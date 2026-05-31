import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/get_current_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

// AuthBloc bridges the UI and business logic
// It RECEIVES events and EMITS states
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithGoogle signInWithGoogle;
  final GetCurrentUser getCurrentUser;

  AuthBloc({
    required this.signInWithGoogle,
    required this.getCurrentUser,
  }) : super(AuthInitialState()) {

    // Register a handler for each event type
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignOutEvent>(_onSignOut);
  }

  // Called on app start — checks if user session exists
  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState()); // show spinner
    final result = await getCurrentUser();
    result.fold(
      // fold runs left function on failure, right function on success
      (failure) => emit(UnauthenticatedState()),
      (user) => user != null
          ? emit(AuthenticatedState(user: user))
          : emit(UnauthenticatedState()),
    );
  }

  // Called when user taps "Continue with Google"
  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    final result = await signInWithGoogle();
    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthenticatedState(user: user)),
    );
  }

  // Called when user taps "Logout"
  Future<void> _onSignOut(
    SignOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    await signInWithGoogle.authRepository.signOut();
    emit(UnauthenticatedState());
  }
}