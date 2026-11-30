import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../widgets/decor.dart';
import '../../data/models/live.dart';
import '../control/booked_atc.dart';
import '../control/control_widgets.dart';
import 'airport_board.dart';
import 'runway_diagram.dart';
import 'tablet_airport.dart';
import '../../core/layout.dart';
import '../../core/l10n.dart';

final airportSearchProvider = FutureProvider.autoDispose
    .family<List<Airport>, String>(
      (ref, query) => ref.read(sftApiProvider).searchAirports(query),
    );

final airportProvider = FutureProvider.autoDispose.family<Airport?, String>(
  (ref, icao) => ref.read(sftApiProvider).airport(icao),
);

final metarProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, icao) => ref.read(sftApiProvider).metar(icao),
);

class AirportSearchScreen extends ConsumerStatefulWidget {
  const AirportSearchScreen({super.key});

  @override
  ConsumerState<AirportSearchScreen> createState() =>
      _AirportSearchScreenState();
}

class _AirportSearchScreenState extends ConsumerState<AirportSearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = _query.length < 3
        ? null
        : ref.watch(airportSearchProvider(_query));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(
                eyebrow: context.l10n.airportsEyebrow,
                title: context.l10n.airportsTitle,
                showBack: true,
              ),
              const SizedBox(height: 16),
              SearchField(
                hint: context.l10n.searchAirportHint,
                onSubmitted: (v) => setState(() => _query = v.trim()),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: switch (results) {
                  null => StateMessage(
                    message: context.l10n.typeThreeLetters,
                    icon: Icons.connecting_airports,
                  ),
                  AsyncData(:final value) when value.isEmpty => NoMatchesCard(
                    message: context.l10n.noAirportsMatch(_query),
                  ),
                  AsyncData(:final value) => ListView.builder(
                    itemCount: value.length,
                    itemBuilder: (_, i) => _AirportRow(airport: value[i]),
                  ),
                  AsyncError(:final error) => ErrorPanel(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(airportSearchProvider(_query)),
                  ),
                  _ => const Loading(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AirportRow extends StatelessWidget {
  final Airport airport;

  const _AirportRow({required this.airport});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push('/airport/${airport.icao}'),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.hairline)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(airport.icao, style: AppText.display(24)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  airport.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(15, weight: FontWeight.w600),
                ),
                Text(
                  [
                    airport.municipality,
                    airport.countryName,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(12, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.colors.textMuted),
        ],
      ),
    ),
  );
}

/// Airport details, laid out as a sheet over the dotted backdrop.
class AirportDetailsScreen extends ConsumerWidget {
  final String icao;

  const AirportDetailsScreen({super.key, required this.icao});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final airport = ref.watch(airportProvider(icao));
    final top = MediaQuery.paddingOf(context).top;
    if (context.isTablet) {
      return Scaffold(
        body: switch (airport) {
          AsyncData(value: final Airport a) => TabletAirportBody(airport: a),
          AsyncData() => StateMessage(
            message: context.l10n.noAirportFound(icao),
          ),
          AsyncError(:final error) => ErrorPanel(
            error: error,
            onRetry: () => ref.invalidate(airportProvider(icao)),
          ),
          _ => const Loading(),
        },
      );
    }

    return Scaffold(
      backgroundColor: context.colors.backdrop,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, top + 8, 16, 12),
            child: Row(
              children: [
                const BackCircleButton(),
                const SizedBox(width: 10),
                Text(
                  icao,
                  style: AppText.mono(15, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(top: BorderSide(color: context.colors.outline)),
              ),
              child: switch (airport) {
                AsyncData(value: final Airport a) => _AirportBody(airport: a),
                AsyncData() => StateMessage(
                  message: context.l10n.noAirportFound(icao),
                ),
                AsyncError(:final error) => ErrorPanel(
                  error: error,
                  onRetry: () => ref.invalidate(airportProvider(icao)),
                ),
                _ => const Loading(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AirportBody extends ConsumerWidget {
  final Airport airport;

  const _AirportBody({required this.airport});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metar = ref.watch(metarProvider(airport.icao));
    final live = ref.watch(liveDataProvider).value;
    final prefix = airport.icao.toUpperCase();
    final controllers =
        live?.activeControllers.where((c) => c.prefix == prefix).toList() ??
        const [];
    final atis =
        live?.atis
            .where((a) => a.callsign.toUpperCase().startsWith('${prefix}_'))
            // Skip ATIS stations that haven't published any text yet.
            .where(
              (a) => a.code != null || a.lines.any((l) => l.trim().isNotEmpty),
            )
            .toList() ??
        const [];
    final place = [
      airport.municipality,
      airport.countryName,
      airport.isoRegion,
    ].where((s) => s.isNotEmpty).join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.dash,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(airport.icao, style: AppText.display(52, height: 0.95)),
            if (airport.iataCode.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: context.colors.dash),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  airport.iataCode,
                  style: AppText.mono(
                    14,
                    weight: FontWeight.w700,
                    color: context.colors.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(airport.name, style: AppText.body(17, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          [
            place,
            if (airport.elevationFeet.isNotEmpty)
              context.l10n.elevationFt(airport.elevationFeet),
          ].where((s) => s.isNotEmpty).join(' · '),
          style: AppText.body(13, color: context.colors.textMuted),
        ),
        const SizedBox(height: 18),
        _BoardLinks(icao: airport.icao),
        const SizedBox(height: 18),
        MetarCard(metar: metar),
        if (airport.runways.isNotEmpty) ...[
          const SizedBox(height: 28),
          RuleHeading(context.l10n.runways),
          RunwaySection(runways: airport.runways),
        ],
        const SizedBox(height: 28),
        RuleHeading(
          context.l10n.onlineControllers,
          trailing: controllers.isEmpty
              ? null
              : Text(
                  '${controllers.length}',
                  style: AppText.mono(12, color: context.colors.textMuted),
                ),
        ),
        if (controllers.isEmpty)
          _EmptyCard(icon: Icons.radar, text: context.l10n.noAtcHere)
        else
          _Card(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                for (final (i, c) in controllers.indexed)
                  ControllerRow(
                    controller: c,
                    showMark: true,
                    divider: i < controllers.length - 1,
                  ),
              ],
            ),
          ),
        AirportBookedSection(
          icao: airport.icao,
          airportName: airport.name,
          leading: const SizedBox(height: 28),
        ),
        if (atis.isNotEmpty) ...[
          const SizedBox(height: 28),
          RuleHeading(context.l10n.atis),
          for (final a in atis) ...[
            _AtisCard(atis: a),
            const SizedBox(height: 12),
          ],
        ],
        if (airport.navaids.isNotEmpty) ...[
          const SizedBox(height: 28),
          RuleHeading(context.l10n.navaids),
          _Card(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                for (final (i, n) in airport.navaids.indexed)
                  _NavaidRow(
                    navaid: n,
                    divider: i < airport.navaids.length - 1,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The way into the arrivals and departures boards, with how many are on each.
class _BoardLinks extends ConsumerWidget {
  final String icao;

  const _BoardLinks({required this.icao});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boards = ref.watch(airportBoardsProvider(icao.toUpperCase()));
    Widget link(String label, int count, IconData icon, String show) =>
        Expanded(
          child: Material(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/airport/$icao/board?show=$show'),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: context.colors.coralInk),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(14, weight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '$count',
                      style: AppText.mono(13, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Row(
      spacing: 10,
      children: [
        link(
          l10n.arrivals,
          boards.arrivals.length,
          Icons.flight_land,
          'arrivals',
        ),
        link(
          l10n.departures,
          boards.departures.length,
          Icons.flight_takeoff,
          'departures',
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Card({required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: child,
  );
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => _Card(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    child: Row(
      children: [
        Icon(icon, color: context.colors.textMuted, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppText.body(14, color: context.colors.textMuted),
          ),
        ),
      ],
    ),
  );
}

/// METAR on a radio-style display, with the observation time pulled from
/// the report's ddhhmmZ group and the station/time tokens dimmed.
class MetarCard extends StatelessWidget {
  final AsyncValue<String?> metar;

  const MetarCard({super.key, required this.metar});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = switch (metar) {
      AsyncData(value: final String m) => m,
      _ => null,
    };
    final observed = text == null
        ? null
        : RegExp(r'\b\d{2}(\d{2})(\d{2})Z\b').firstMatch(text);
    final tokens = text?.split(RegExp(r'\s+')) ?? const <String>[];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: context.colors.display,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.displayEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.metar,
                style: AppText.eyebrow(color: context.colors.displayCaption),
              ),
              const Spacer(),
              if (observed != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n.observedAt(
                      '${observed.group(1)}:${observed.group(2)}Z',
                    ),
                    style: AppText.mono(11, color: context.colors.displayTag),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (text == null)
            Text(switch (metar) {
              AsyncData() => l10n.noMetar,
              AsyncError() => l10n.metarFailed,
              _ => l10n.loading,
            }, style: AppText.body(14, color: context.colors.displayMuted))
          else
            Text.rich(
              TextSpan(
                children: [
                  for (final (i, t) in tokens.indexed)
                    TextSpan(
                      text: i == tokens.length - 1 ? t : '$t ',
                      style: AppText.mono(
                        15,
                        height: 1.6,
                        // Station and time are context; the weather is the point.
                        color: i < 2
                            ? context.colors.displayMuted
                            : context.colors.displayText,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// ATIS as an information board: the letter on a white tile, the text below.
class _AtisCard extends StatelessWidget {
  final AtisSummary atis;

  const _AtisCard({required this.atis});

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.text,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                atis.code ?? '–',
                style: AppText.display(36, color: context.colors.background),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.atisInformation.toUpperCase(),
                    style: AppText.eyebrow(color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    atis.callsign,
                    style: AppText.mono(16, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (atis.lines.any((l) => l.trim().isNotEmpty)) ...[
          const SizedBox(height: 12),
          TicketDivider(notchColor: context.colors.surface),
          const SizedBox(height: 10),
          Text(
            atis.lines.join(' '),
            style: AppText.mono(
              12,
              color: context.colors.textSoft,
              height: 1.7,
            ),
          ),
        ],
      ],
    ),
  );
}

class _NavaidRow extends StatelessWidget {
  final Navaid navaid;
  final bool divider;

  const _NavaidRow({required this.navaid, required this.divider});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: divider
          ? Border(bottom: BorderSide(color: context.colors.hairline))
          : null,
    ),
    child: Row(
      children: [
        Container(
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: context.colors.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            navaid.type == 'VOR-DME' ? 'VOR' : navaid.type,
            style: AppText.mono(
              11,
              weight: FontWeight.w700,
              color: context.colors.textSoft,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(navaid.ident, style: AppText.mono(15, weight: FontWeight.w700)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            navaid.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(13, color: context.colors.textMuted),
          ),
        ),
      ],
    ),
  );
}
