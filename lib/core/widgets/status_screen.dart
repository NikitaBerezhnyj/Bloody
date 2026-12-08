import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class StatusScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  const StatusScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal:
                  KoloSpace.xl + koloGutter(MediaQuery.sizeOf(context).width),
              vertical: KoloSpace.xl,
            ),
            child: Column(
              children: [
                KoloMark(icon, filled: true),
                const SizedBox(height: KoloSpace.lg),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KoloSpace.sm),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: KoloBottomAction(
        label: actionLabel,
        onPressed: onAction,
      ),
    );
  }
}
