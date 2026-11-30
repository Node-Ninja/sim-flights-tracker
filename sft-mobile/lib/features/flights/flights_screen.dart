import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../widgets/notice_banner.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import 'flight_widgets.dart';
import 'my_flight.dart';
import 'tablet_flights.dart';
import '../../core/layout.dart';
import '../../core/l10n.dart';

class FlightsScreen extends ConsumerStatefulWidget {
  const FlightsScreen({super.key});

  @override
  ConsumerState<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends ConsumerState<FlightsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    if (context.isTablet) return const TabletFlightsScreen();
    final live = ref.watch(liveDataProvider);
    final count = live.value?.flights.length;
    final network = ref.watch(networkProvider).label;
    final mine = ref.watch(myFlightProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(liveDataProvider.notifier).refresh(),
      child: CustomScrollView(
        slivers: [
          PinnedSearchHeader(
            eyebrow: count == null
                ? network
                : context.l10n.eyebrowAirborne(thousands(count), network),
            title: context.l10n.flightsTitle,
            hint: context.l10n.searchFlightHint,
            onChanged: (v) => setState(() => _query = v.trim().toUpperCase()),
            art: const Positioned(right: -24, top: 18, child: _RouteArt()),
          ),
          const SliverToBoxAdapter(
            child: NoticeCard(padding: EdgeInsets.fromLTRB(16, 4, 16, 8)),
          ),
          switch (live) {
            AsyncData(:final value) => () {
              final flights = value.flights
                  .where(
                    (f) =>
                        _query.isEmpty ||
                        f.callsign.toUpperCase().contains(_query),
                  )
                  .toList();
              if (flights.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _query.isEmpty
                      ? StateMessage(message: context.l10n.noFlightsOnline)
                      : NoMatchesCard(
                          message: context.l10n.noFlightsMatch(_query),
                        ),
                );
              }
              // Pinned above the rest, unless a search is narrowing the list.
              final pinned = _query.isEmpty ? mine : null;
              final others = pinned == null
                  ? flights
                  : flights
                        .where((f) => f.callsign != pinned.callsign)
                        .toList();
              return SliverMainAxisGroup(
                slivers: [
                  if (pinned != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.yourFlightCaps,
                              style: AppText.eyebrow(
                                color: context.colors.coralSoft,
                              ),
                            ),
                            const SizedBox(height: 10),
                            BoardingPassCard(flight: pinned, mine: true),
                            const SizedBox(height: 20),
                            Text(
                              context.l10n.allFlightsCaps,
                              style: AppText.eyebrow(
                                color: context.colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverList.separated(
                      itemCount: others.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (_, i) => BoardingPassCard(
                        flight: others[i],
                        mine: others[i].callsign == mine?.callsign,
                      ),
                    ),
                  ),
                ],
              );
            }(),
            AsyncError(:final error) => SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorPanel(
                error: error,
                onRetry: () => ref.invalidate(liveDataProvider),
              ),
            ),
            _ => const SliverFillRemaining(
              hasScrollBody: false,
              child: Loading(),
            ),
          },
        ],
      ),
    );
  }
}

/// Faint route illustration for the header: two dashed great-circle arcs
/// between airport dots, with a plane on one of them.
class _RouteArt extends StatelessWidget {
  const _RouteArt();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: const Size(220, 130),
      painter: _RouteArtPainter(context.colors),
    ),
  );
}

class _RouteArtPainter extends CustomPainter {
  final AppPalette colors;
  _RouteArtPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final a = Offset(size.width * 0.08, size.height * 0.85);
    final b = Offset(size.width * 0.92, size.height * 0.30);
    final c = Offset(size.width * 0.30, size.height * 0.18);
    final d = Offset(size.width * 0.96, size.height * 0.80);

    final arc1 = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.05, b.dx, b.dy);
    final arc2 = Path()
      ..moveTo(c.dx, c.dy)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.20, d.dx, d.dy);

    _dashed(canvas, arc1, AppColors.teal.withValues(alpha: 0.45));
    _dashed(canvas, arc2, AppColors.coral.withValues(alpha: 0.35));

    for (final p in [a, b, c, d]) {
      canvas.drawCircle(p, 4, Paint()..color = colors.background);
      canvas.drawCircle(
        p,
        4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colors.dash,
      );
    }

    // Plane two-thirds along the first arc, pointing along the path.
    final metric = arc1.computeMetrics().first;
    final tangent = metric.getTangentForOffset(metric.length * 0.62)!;
    canvas.drawCircle(
      tangent.position,
      14,
      Paint()..color = AppColors.teal.withValues(alpha: 0.14),
    );
    const icon = Icons.flight;
    final plane = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 20,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: colors.tealBright.withValues(alpha: 0.6),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    // The glyph points up; rotate it onto the path direction.
    canvas.rotate(-tangent.angle + 1.5708);
    plane.paint(canvas, Offset(-plane.width / 2, -plane.height / 2));
    canvas.restore();
  }

  void _dashed(Canvas canvas, Path path, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RouteArtPainter old) => old.colors != colors;
}
