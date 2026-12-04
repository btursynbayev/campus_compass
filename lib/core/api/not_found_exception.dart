part of 'api_exception.dart';

final class NotFoundException extends ApiException {
  const NotFoundException() : super('This item is no longer available.');
}
