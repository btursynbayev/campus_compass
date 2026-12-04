part of 'api_exception.dart';

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No internet connection.');
}
