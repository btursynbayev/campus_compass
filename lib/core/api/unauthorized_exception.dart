part of 'api_exception.dart';

final class UnauthorizedException extends ApiException {
  const UnauthorizedException()
    : super('Your session has expired. Please sign in again.');
}
