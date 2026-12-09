import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';

class StepWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  const StepWrapper({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          koloSidePadding(MediaQuery.sizeOf(context).width),
          8,
          koloSidePadding(MediaQuery.sizeOf(context).width),
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: KoloSpace.lg),
            Text(title, style: textTheme.titleLarge),
            const SizedBox(height: KoloSpace.lg),
            child,
          ],
        ),
      ),
    );
  }
}
