part of 'api_exception.dart';

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error ($statusCode).');
  final int statusCode;
}
