import 'package:equatable/equatable.dart';

/// Base failure class used in Either<Failure, T> return types.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'A database error occurred.']);
}

class HealthPermissionFailure extends Failure {
  const HealthPermissionFailure([super.message = 'Health data permission denied.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class SubscriptionFailure extends Failure {
  const SubscriptionFailure([super.message = 'Subscription check failed.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Input validation failed.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
