import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';

class WidgetPromptScreen extends StatefulWidget {
  const WidgetPromptScreen({super.key});

  @override
  State<WidgetPromptScreen> createState() => _WidgetPromptScreenState();
}

class _WidgetPromptScreenState extends State<WidgetPromptScreen> {
  bool _showInstructions = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal:
                KoloSpace.xl + koloGutter(MediaQuery.sizeOf(context).width),
          ),
          child: AnimatedSwitcher(
            duration: koloDuration(context, const Duration(milliseconds: 300)),
            child: _showInstructions
                ? const _InstructionsView()
                : const _PromoView(),
          ),
        ),
      ),
      bottomNavigationBar: _showInstructions
          ? KoloBottomAction(
              label: t.done,
              onPressed: () => Navigator.pop(context),
            )
          : KoloBottomAction(
              label: t.widgetPromptAdd,
              onPressed: () => setState(() => _showInstructions = true),
              secondary: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t.notNow),
              ),
            ),
    );
  }
}

class _PromoView extends StatelessWidget {
  const _PromoView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      children: [
        const Spacer(flex: 2),
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: KoloRadius.container,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.opacity_rounded,
                color: colorScheme.onPrimary,
                size: 28,
              ),
              const SizedBox(height: KoloSpace.sm),
              Text(
                '42',
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(height: KoloSpace.xs),
              Text(
                t.daysUntilNextDonation,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          t.widgetPromptTitle,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: KoloSpace.md),
        Text(
          t.widgetPromptBody,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const Spacer(flex: 2),
        const Spacer(),
      ],
    );
  }
}

class _InstructionsView extends StatelessWidget {
  const _InstructionsView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final steps = [
      (icon: Icons.touch_app_rounded, text: t.widgetStep1),
      (icon: Icons.widgets_rounded, text: t.widgetStep2),
      (icon: Icons.search_rounded, text: t.widgetStep3),
      (icon: Icons.open_with_rounded, text: t.widgetStep4),
    ];

    return Column(
      children: [
        const Spacer(),
        Icon(Icons.widgets_rounded, color: colorScheme.primary, size: 48),
        const SizedBox(height: KoloSpace.md),
        Text(
          t.widgetInstructionsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: KoloSpace.xl),
        ...steps.indexed.map(((int, ({IconData icon, String text})) entry) {
          final (i, step) = entry;
          return Padding(
            padding: const EdgeInsets.only(bottom: KoloSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: KoloSpace.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: KoloSpace.xs),
                    child: Text(step.text, style: theme.textTheme.bodyLarge),
                  ),
                ),
              ],
            ),
          );
        }),
        const Spacer(),
      ],
    );
  }
}
