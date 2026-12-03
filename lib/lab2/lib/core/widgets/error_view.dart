import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'error_message.dart';
import 'message_view.dart';

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final text = errorMessage(error);
    return switch (error) {
      NoConnectionException() => MessageView(
        Icons.wifi_off,
        text,
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
      ServerException() => MessageView(
        Icons.cloud_off,
        text,
        actionLabel: 'Retry',
        onAction: onRetry,
      ),
      ClientErrorException() ||
      NotFoundException() ||
      BadResponseException() => MessageView(Icons.error_outline, text),
      UnauthorizedException() => MessageView(Icons.lock_outline, text),
    };
  }
}
