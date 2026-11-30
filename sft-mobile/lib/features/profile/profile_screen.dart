import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/vatsim_user.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../core/settings.dart';
import 'auth.dart';
import 'history_sheets.dart';
import '../../core/l10n.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(vatsimUserProvider);

    return Scaffold(
      body: switch (user) {
        AsyncData(value: final VatsimUser u) => _SignedIn(user: u),
        AsyncData() => const _SignedOut(),
        AsyncError(:final error) => _SignedOut(
          error: describeError(context, error),
        ),
        _ => const Loading(),
      },
    );
  }
}

class _Header extends StatelessWidget {
  final Widget child;

  const _Header({required this.child});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 250 + top,
      child: DottedBackdrop(
        child: Stack(
          children: [
            Positioned(
              left: 16,
              top: top + 8,
              child: const BackCircleButton(onBackdrop: true),
            ),
            Positioned(left: 20, right: 20, bottom: 22, child: child),
          ],
        ),
      ),
    );
  }
}

class _SignedOut extends ConsumerStatefulWidget {
  final String? error;

  const _SignedOut({this.error});

  @override
  ConsumerState<_SignedOut> createState() => _SignedOutState();
}

class _SignedOutState extends ConsumerState<_SignedOut> {
  bool _starting = false;

  Future<void> _signIn() async {
    setState(() => _starting = true);
    try {
      final uri = await ref.read(authIdProvider.notifier).start();
      if (mounted) await context.push('/profile/sign-in', extra: uri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeError(context, e))));
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.zero,
    children: [
      _Header(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.vatsimProfileCaps,
              style: AppText.eyebrow(color: context.colors.tealBright),
            ),
            const SizedBox(height: 6),
            Text(context.l10n.signInWithVatsim, style: AppText.display(34)),
            const SizedBox(height: 6),
            Text(
              context.l10n.profileSignInIntro,
              style: AppText.body(14, color: context.colors.textSoft),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.error != null) ...[
              Text(
                widget.error!,
                style: AppText.body(13, color: context.colors.coralSoft),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: _starting ? null : _signIn,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: AppColors.onAccent,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: AppText.body(15, weight: FontWeight.w700),
              ),
              child: Text(
                _starting
                    ? context.l10n.starting
                    : context.l10n.signInWithVatsim,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SignedIn extends ConsumerStatefulWidget {
  final VatsimUser user;

  const _SignedIn({required this.user});

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  bool _atc = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final hours = ref.watch(vatsimHoursProvider(user.cid)).value;
    final history = ref.watch(
      _atc ? atcHistoryProvider(user.cid) : flightHistoryProvider(user.cid),
    );
    // Filed plans, matched to past flights by their connection id.
    final plans = _atc
        ? const <int, PastFlightPlan>{}
        : {
            for (final p
                in ref.watch(flightPlanHistoryProvider(user.cid)).value ??
                    const <PastFlightPlan>[])
              p.connectionId: p,
          };

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Header(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: _ArcPainter()),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.surfaceRaised,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              user.initials,
                              style: AppText.display(24),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: AppText.display(28),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.cidValue(user.cid),
                      style: AppText.mono(13, color: context.colors.textMuted),
                    ),
                    Text(
                      [
                        user.country,
                        user.division,
                      ].where((s) => s.isNotEmpty).join(' · '),
                      style: AppText.body(13, color: context.colors.textSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _RatingChip(
                    label: context.l10n.pilotRating,
                    value: user.pilotRating,
                  ),
                  _RatingChip(
                    label: context.l10n.controllerRating,
                    value: user.controllerRating,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _Hours(hours: hours),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.colors.hairline),
                  ),
                ),
                child: Row(
                  children: [
                    _TabButton(
                      label: context.l10n.flightHistory,
                      selected: !_atc,
                      onTap: () => setState(() => _atc = false),
                    ),
                    const SizedBox(width: 22),
                    _TabButton(
                      label: context.l10n.controlHistory,
                      selected: _atc,
                      onTap: () => setState(() => _atc = true),
                    ),
                  ],
                ),
              ),
              switch (history) {
                AsyncData(:final value) when value.isEmpty => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    context.l10n.nothingYet,
                    style: AppText.body(14, color: context.colors.textMuted),
                  ),
                ),
                AsyncData(:final value) => Column(
                  children: [
                    for (final item in value.take(25))
                      _SessionRow(
                        item: item,
                        onTap: _atc
                            ? () => showAtcSessionSheet(context, item)
                            : switch (plans[item.id]) {
                                final plan? => () => showPastFlightPlanSheet(
                                  context,
                                  item,
                                  plan,
                                ),
                                null => null,
                              },
                      ),
                  ],
                ),
                AsyncError(:final error) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    describeError(context, error),
                    style: AppText.body(13, color: context.colors.textMuted),
                  ),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Loading(),
                ),
              },
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => ref.read(authIdProvider.notifier).signOut(),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.coralSoft,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  context.l10n.signOutVatsim,
                  style: AppText.body(
                    14,
                    weight: FontWeight.w600,
                    color: context.colors.coralSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawArc(
      rect.deflate(2),
      2.2,
      5.0,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = AppColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RatingChip extends StatelessWidget {
  final String label;
  final String value;

  const _RatingChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      border: Border.all(color: context.colors.outline),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: AppText.body(12, color: context.colors.textMuted),
          ),
          TextSpan(
            text: value.isEmpty ? '—' : value,
            style: AppText.mono(12, weight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _Hours extends StatelessWidget {
  final VatsimHours? hours;

  const _Hours({required this.hours});

  @override
  Widget build(BuildContext context) {
    final h = hours;
    String fmt(double? v) => v == null ? '—' : thousands(v.round());
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HourBlock(
                value: fmt(h?.pilot),
                label: context.l10n.pilotHours,
              ),
            ),
            Expanded(
              child: _HourBlock(
                value: fmt(h?.atc),
                label: context.l10n.atcHours,
                divider: true,
              ),
            ),
            Expanded(
              child: _HourBlock(
                value: fmt(h?.sup),
                label: context.l10n.supHours,
                divider: true,
              ),
            ),
          ],
        ),
        if (h != null && h.pilot + h.atc > 0) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (h.pilot > 0)
                    Expanded(
                      flex: h.pilot.round().clamp(1, 1 << 30),
                      child: const ColoredBox(color: AppColors.coral),
                    ),
                  if (h.pilot > 0 && h.atc > 0) const SizedBox(width: 3),
                  if (h.atc > 0)
                    Expanded(
                      flex: h.atc.round().clamp(1, 1 << 30),
                      child: const ColoredBox(color: AppColors.teal),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HourBlock extends StatelessWidget {
  final String value;
  final String label;
  final bool divider;

  const _HourBlock({
    required this.value,
    required this.label,
    this.divider = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.only(left: divider ? 14 : 0),
    decoration: BoxDecoration(
      border: divider
          ? Border(left: BorderSide(color: context.colors.hairline))
          : null,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppText.display(40)),
        const SizedBox(height: 2),
        Text(label, style: AppText.body(12, color: context.colors.textMuted)),
      ],
    ),
  );
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      decoration: BoxDecoration(
        border: selected
            ? const Border(bottom: BorderSide(color: AppColors.coral, width: 2))
            : null,
      ),
      child: Text(
        label,
        style: AppText.body(
          15,
          weight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? context.colors.text : context.colors.textMuted,
        ),
      ),
    ),
  );
}

class _SessionRow extends ConsumerWidget {
  final SessionItem item;

  /// Opens the session's details; rows without any show no chevron.
  final VoidCallback? onTap;

  const _SessionRow({required this.item, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(timeFormatterProvider);
    final start = item.start;
    final end = item.end;
    final when = start == null
        ? ''
        : '${time.day(start)} · ${time.compact(start)}${end == null ? '' : ' – ${time.compact(end)}'}';
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.hairline)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.callsign,
                    style: AppText.mono(15, weight: FontWeight.w700),
                  ),
                  if (when.isNotEmpty)
                    Text(
                      when,
                      style: AppText.body(12, color: context.colors.textMuted),
                    ),
                ],
              ),
            ),
            Text(
              item.duration == null
                  ? context.l10n.onlineNow
                  : durationText(context.l10n, item.duration!),
              style: AppText.mono(13, color: context.colors.textSoft),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              // Teal, so rows with details stand out in the list.
              Icon(
                Icons.chevron_right,
                size: 22,
                color: context.colors.tealBright,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
