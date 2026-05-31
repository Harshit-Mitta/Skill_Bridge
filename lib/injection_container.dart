import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/user_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/sign_in_with_google.dart';
import 'domain/usecases/get_current_user.dart';
import 'presentation/auth/auth_bloc.dart';
import 'presentation/home/home_bloc.dart';

// GetIt is our service locator
// sl = Service Locator (short name for convenience)
final sl = GetIt.instance;

// init() is called once in main.dart before the app starts
// It registers every class so they can be retrieved later anywhere
Future<void> init() async {

  // ─── BLoCs ─────────────────────────────────────────────────
  // registerFactory creates a NEW instance every time it is called
  sl.registerFactory(() => AuthBloc(
    signInWithGoogle: sl(),
    getCurrentUser: sl(),
  ));

  sl.registerFactory(() => HomeBloc(
    userRepository: sl(),
  ));

  // ─── Use Cases ─────────────────────────────────────────────
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  // ─── Repositories ──────────────────────────────────────────
  // registerLazySingleton creates ONE instance shared everywhere
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      firebaseAuth: sl(),
    ),
  );

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: sl()),
  );

  // ─── Data Sources ──────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );

  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(firestore: sl()),
  );

  // ─── External (Firebase) ───────────────────────────────────
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
}