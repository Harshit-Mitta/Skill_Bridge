
abstract class Failure {
  final String message;
  const Failure(this.message);
}

// Each error type is a specific class
// This lets us show different messages for different errors
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Resource not found']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local data error']);
}