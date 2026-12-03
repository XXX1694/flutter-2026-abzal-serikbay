import '../api/api_exception.dart';

String errorMessage(ApiException e) => switch (e) {
  NoConnectionException() => 'No connection',
  ServerException(:final status) => 'Server error $status',
  ClientErrorException(:final status) => 'Request rejected ($status)',
  NotFoundException() => 'Not found',
  UnauthorizedException() => 'Please sign in again',
  BadResponseException() => 'The server sent something unexpected',
};
