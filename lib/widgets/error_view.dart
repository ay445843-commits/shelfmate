import 'package:flutter/material.dart';
import '../services/api_exception.dart';

class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onRetry,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;

  factory StateMessage.fromError(ApiException e, VoidCallback onRetry) {
    final icon = switch (e.type) {
      ApiErrorType.offline => Icons.wifi_off,
      ApiErrorType.timeout => Icons.timer_off,
      _ => Icons.error_outline,
    };
    return StateMessage(
        icon: icon, title: e.message, subtitle: 'Please try again.', onRetry: onRetry);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, textAlign: TextAlign.center),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry')),
          ],
        ]),
      ),
    );
  }
}
