import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n.dart';
import '../core/notice.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Info notice as a card, for the top of Home and the list tabs. Shows
/// nothing for outage notices (the shell's strip covers those).
class NoticeCard extends ConsumerWidget {
  final EdgeInsetsGeometry padding;

  const NoticeCard({super.key, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(noticeProvider);
    if (notice == null || notice.isOutage) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: padding,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colors.outline),
            boxShadow: [
              BoxShadow(
                color: context.colors.shadow,
                blurRadius: 30,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.campaign_outlined,
                  size: 19,
                  color: context.colors.tealBright,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 1),
                    Text(
                      l10n.noticeEyebrow,
                      style: AppText.mono(
                        10,
                        color: context.colors.tealBright,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(notice.message, style: AppText.body(14, height: 1.45)),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.dismissNotice,
                onPressed: () => ref.read(noticeProvider.notifier).dismiss(),
                icon: const Icon(Icons.close, size: 18),
                color: context.colors.textMuted,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outage notice as a full-width strip under the status bar, on every tab
/// but the Map. It can be collapsed to one line, never dismissed.
class NoticeStrip extends ConsumerWidget {
  const NoticeStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(noticeProvider);
    if (notice == null || !notice.isOutage) return const SizedBox.shrink();
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return Semantics(
      liveRegion: true,
      container: true,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, top + 4, 4, 8),
          decoration: BoxDecoration(
            color: context.colors.amberFill,
            border: Border(bottom: BorderSide(color: context.colors.amberEdge)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: context.colors.amber,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.serviceNotice,
                        style: AppText.mono(
                          10,
                          weight: FontWeight.w700,
                          color: context.colors.amber,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        notice.message,
                        maxLines: notice.collapsed ? 1 : null,
                        overflow: notice.collapsed
                            ? TextOverflow.ellipsis
                            : TextOverflow.visible,
                        style: AppText.body(
                          14,
                          color: context.colors.amberText,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: notice.collapsed
                    ? l10n.expandNotice
                    : l10n.collapseNotice,
                onPressed: () =>
                    ref.read(noticeProvider.notifier).toggleCollapsed(),
                icon: AnimatedRotation(
                  turns: notice.collapsed ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.keyboard_arrow_up),
                ),
                color: context.colors.amberSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Either notice on the full-screen Map: a one-line pill under the search
/// bar and legend that opens into a card. Info can be dismissed; outage
/// only folds back.
class NoticePill extends ConsumerStatefulWidget {
  const NoticePill({super.key});

  @override
  ConsumerState<NoticePill> createState() => _NoticePillState();
}

class _NoticePillState extends ConsumerState<NoticePill> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final notice = ref.watch(noticeProvider);
    if (notice == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final outage = notice.isOutage;
    final accent = outage ? context.colors.amber : context.colors.tealBright;
    final eyebrow = outage ? l10n.serviceNotice : 'NOTAM';
    final textColor = outage ? context.colors.amberText : context.colors.text;

    final closeButton = outage
        ? null
        : IconButton(
            tooltip: l10n.dismissNotice,
            onPressed: () => ref.read(noticeProvider.notifier).dismiss(),
            icon: const Icon(Icons.close, size: 16),
            color: context.colors.textMuted,
          );

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Material(
            color: outage ? context.colors.amberFill : context.colors.panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_open ? 18 : 22),
              side: BorderSide(
                color: outage
                    ? context.colors.amberEdge
                    : context.colors.outline,
              ),
            ),
            elevation: 6,
            shadowColor: Colors.black54,
            clipBehavior: Clip.antiAlias,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 0, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                eyebrow,
                                style: AppText.mono(
                                  10,
                                  weight: FontWeight.w700,
                                  color: accent,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notice.message,
                                style: AppText.body(
                                  14,
                                  color: textColor,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.collapseNotice,
                          onPressed: () => setState(() => _open = false),
                          icon: const Icon(Icons.keyboard_arrow_up),
                          color: context.colors.textMuted,
                        ),
                      ],
                    ),
                  )
                : SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            button: true,
                            label: l10n.expandNotice,
                            child: InkWell(
                              onTap: () => setState(() => _open = true),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      eyebrow,
                                      style: AppText.mono(
                                        10,
                                        weight: FontWeight.w700,
                                        color: accent,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        notice.message,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.body(
                                          13,
                                          weight: FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        ?closeButton,
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
