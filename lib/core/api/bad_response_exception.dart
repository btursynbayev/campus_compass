part of 'api_exception.dart';

final class BadResponseException extends ApiException {
  const BadResponseException(this.resource, this.field)
    : super('The server returned invalid $resource data ($field).');
  final String resource;
  final String field;
}
