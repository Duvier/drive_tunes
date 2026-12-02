import 'dart:ui';

import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Tarjeta de modal: #1E1E22, radio 20, título en serif.
class DSModal extends StatelessWidget {
  const DSModal({
    required this.title,
    required this.actions,
    this.message,
    this.content,
    super.key,
  });

  final String title;
  final String? message;
  final Widget? content;

  /// Botones del modal (p. ej. [DSSecondaryButton] y [DSDestructiveButton]).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: title,
      child: Container(
        padding: const EdgeInsets.all(DSSpacing.lg),
        decoration: const BoxDecoration(
          color: DSColors.surface,
          borderRadius: DSRadius.modal,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: DSTypography.modalTitle),
            if (message != null) ...[
              const SizedBox(height: DSSpacing.sm),
              Text(
                message!,
                style: DSTypography.body.copyWith(
                  color: DSColors.textSecondary,
                ),
              ),
            ],
            if (content != null) ...[
              const SizedBox(height: DSSpacing.md),
              content!,
            ],
            const SizedBox(height: DSSpacing.lg),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: DSSpacing.sm),
              actions[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Abre un [DSModal] con backdrop rgba(0,0,0,0.75) + blur(8).
Future<T?> showDSModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: DSColors.backdrop,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, __) => BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: DSEffects.modalBlur,
        sigmaY: DSEffects.modalBlur,
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(DSSpacing.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Material(
                type: MaterialType.transparency,
                child: builder(context),
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}
