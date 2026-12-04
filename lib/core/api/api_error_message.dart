import 'api_exception.dart';

String apiErrorMessage(ApiException error) => switch (error) {
  NoConnectionException() =>
    'You are offline. Check your connection and retry.',
  UnauthorizedException() => 'Your session expired. Please sign in again.',
  NotFoundException() => 'This item is gone. Go back and refresh the list.',
  ClientException(:final statusCode) =>
    'The request was rejected ($statusCode).',
  ServerException(:final statusCode) =>
    'The server is having a problem ($statusCode).',
  BadResponseException() => 'The server returned data we could not read.',
};
