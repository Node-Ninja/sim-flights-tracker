import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// A tablet dashboard panel.
class TabletPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;

  const TabletPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borderColor ?? context.colors.hairline),
    ),
    child: child,
  );
}

/// A small "— HEADING" with a coral rule, in the mono eyebrow style.
class PanelHeading extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsets padding;

  const PanelHeading(
    this.text, {
    super.key,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Container(width: 18, height: 2, color: AppColors.coral),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.eyebrow(color: context.colors.textSoft),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Eyebrow over a big title, heading a tablet screen or its list column.
class PaneTitle extends StatelessWidget {
  final String eyebrow;
  final String title;

  const PaneTitle({super.key, required this.eyebrow, required this.title});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.eyebrow(color: context.colors.tealBright),
      ),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(title, maxLines: 1, style: AppText.display(36)),
      ),
    ],
  );
}

/// A filter or toggle pill: teal tint when on.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Sits on a map rather than a page.
  final bool onMap;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onMap = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected
          ? Color.alphaBlend(
              AppColors.teal.withValues(alpha: 0.22),
              onMap ? context.colors.panel : Colors.transparent,
            )
          : onMap
          ? context.colors.panel
          : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.teal.withValues(alpha: 0.5)
              : context.colors.outline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              13,
              weight: FontWeight.w600,
              color: selected
                  ? context.colors.tealBright
                  : context.colors.textSoft,
            ),
          ),
        ),
      ),
    ),
  );
}

/// One-of-many choice: a track with the chosen option filled teal.
class SegmentChoice<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const SegmentChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.hairline),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      spacing: 3,
      children: [
        for (final (value, label) in options)
          Expanded(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              selected: value == selected,
              button: true,
              child: Material(
                color: value == selected ? AppColors.teal : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onChanged(value),
                  child: SizedBox(
                    height: 38,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: AppText.body(
                              13,
                              weight: FontWeight.w600,
                              color: value == selected
                                  ? AppColors.onAccent
                                  : context.colors.textSoft,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A rounded row in a master list, outlined in teal when selected.
class SelectableRow extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  const SelectableRow({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected
          ? AppColors.teal.withValues(alpha: 0.10)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: selected
            ? const BorderSide(color: AppColors.teal, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// The tablet's primary and secondary buttons, side by side or alone.
class PaneButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final IconData? icon;

  const PaneButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final text = AppText.body(14, weight: FontWeight.w700);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    return primary
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.onAccent,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: shape,
              textStyle: text,
            ),
            child: child,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.text,
              side: BorderSide(color: context.colors.outline),
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: shape,
              textStyle: text,
            ),
            child: child,
          );
  }
}
