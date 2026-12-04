part of 'api_exception.dart';

final class ClientException extends ApiException {
  const ClientException(this.statusCode)
    : super('Request failed ($statusCode).');
  final int statusCode;
}
