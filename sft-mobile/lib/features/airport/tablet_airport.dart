import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../widgets/common.dart';
import '../control/booked_atc.dart';
import '../control/control_widgets.dart';
import '../map/airport_boundaries.dart';
import '../map/live_map.dart';
import '../tablet/tablet_widgets.dart';
import 'airport_board.dart';
import 'airport_screens.dart';
import 'runway_diagram.dart';

/// The tablet's airport page: arrivals and departures boards side by side,
/// with runways, ATC and the ground beside them.
class TabletAirportBody extends ConsumerWidget {
  final Airport airport;

  const TabletAirportBody({super.key, required this.airport});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boards = ref.watch(airportBoardsProvider(airport.icao.toUpperCase()));
    final metar = ref.watch(metarProvider(airport.icao));
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final place = [
      airport.municipality,
      airport.countryName,
      if (airport.elevationFeet.isNotEmpty)
        l10n.elevationFt(airport.elevationFeet),
    ].where((s) => s.isNotEmpty).join(' · ');
    final arrivals = _BoardPanel(
      title: l10n.arrivals,
      entries: boards.arrivals,
      departures: false,
    );
    final departures = _BoardPanel(
      title: l10n.departures,
      entries: boards.departures,
      departures: true,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= tabletWideContent;
        final header = Padding(
          padding: EdgeInsets.fromLTRB(20, top + 12, 20, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackCircleButton(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 10,
                      children: [
                        Text(airport.icao, style: AppText.display(40)),
                        Text(
                          airport.name,
                          style: AppText.body(17, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(12, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (wide) ...[
                const SizedBox(width: 16),
                SizedBox(width: 420, child: MetarCard(metar: metar)),
              ],
            ],
          ),
        );
        if (wide) {
          return Column(
            children: [
              header,
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Expanded(flex: 8, child: arrivals),
                      Expanded(flex: 8, child: departures),
                      SizedBox(
                        width: 340,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            for (final panel in _sidePanels(
                              context,
                              ref,
                              airport,
                            ))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: panel,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return ListView(
          padding: EdgeInsets.only(bottom: bottom + 16),
          children: [
            header,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  MetarCard(metar: metar),
                  SizedBox(
                    height: 500,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Expanded(child: arrivals),
                        Expanded(child: departures),
                      ],
                    ),
                  ),
                  ..._sidePanels(context, ref, airport),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _sidePanels(
    BuildContext context,
    WidgetRef ref,
    Airport airport,
  ) {
    final l10n = context.l10n;
    final live = ref.watch(liveDataProvider).value;
    final controllers = controllersAtAirport(
      airport.icao.toUpperCase(),
      live?.activeControllers ?? const [],
    );
    return [
      _GroundPanel(airport: airport),
      TabletPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PanelHeading(l10n.atcOnlineCount(controllers.length)),
            const SizedBox(height: 4),
            if (controllers.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.noAtcHere,
                  style: AppText.body(13, color: context.colors.textMuted),
                ),
              )
            else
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
        panel: true,
      ),
      if (airport.runways.isNotEmpty)
        TabletPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanelHeading(l10n.runways),
              const SizedBox(height: 10),
              RunwaySection(runways: airport.runways),
            ],
          ),
        ),
    ];
  }
}

class _BoardPanel extends ConsumerWidget {
  final String title;
  final List<BoardEntry> entries;
  final bool departures;

  const _BoardPanel({
    required this.title,
    required this.entries,
    required this.departures,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = ref.watch(timeFormatterProvider);
    Text head(String text, {TextAlign? align}) => Text(
      text,
      maxLines: 1,
      textAlign: align,
      style: AppText.body(
        11,
        weight: FontWeight.w600,
        color: context.colors.textMuted,
      ),
    );
    return TabletPanel(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelHeading(
            title,
            trailing: Text(
              l10n.totalCount(entries.length),
              style: AppText.mono(11, color: context.colors.textMuted),
            ),
          ),
          const SizedBox(height: 10),
          _BoardColumns(
            flight: head(l10n.colFlight),
            other: head(departures ? l10n.colTo : l10n.colFrom),
            type: head(l10n.colType),
            lead: head(departures ? l10n.colAlt : l10n.eta),
            status: head(l10n.colStatus),
          ),
          const SizedBox(height: 6),
          Divider(height: 1, color: context.colors.hairline),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      departures ? l10n.noDeparturesNow : l10n.noArrivalsNow,
                      textAlign: TextAlign.center,
                      style: AppText.body(13, color: context.colors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: entries.length,
                    itemExtent: 40,
                    itemBuilder: (_, i) {
                      final e = entries[i];
                      return InkWell(
                        onTap: () =>
                            context.push('/flight/${e.flight.callsign}'),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: context.colors.hairline,
                              ),
                            ),
                          ),
                          child: _BoardColumns(
                            flight: Text(
                              e.flight.callsign,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.mono(12, weight: FontWeight.w700),
                            ),
                            other: Text(
                              e.otherIcao,
                              maxLines: 1,
                              style: AppText.mono(
                                12,
                                color: context.colors.textSoft,
                              ),
                            ),
                            type: Text(
                              e.flight.aircraftType ?? '—',
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: AppText.mono(
                                11,
                                color: context.colors.textMuted,
                              ),
                            ),
                            lead: Text(
                              departures
                                  ? boardDetail(e, departures: true)
                                  : e.eta == null
                                  ? '—'
                                  : time.compact(e.eta!),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: AppText.mono(
                                11,
                                color: context.colors.textSoft,
                              ),
                            ),
                            status: Text(
                              boardStatusLabel(l10n, e.status),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                11.5,
                                weight: FontWeight.w600,
                                color: boardStatusColor(
                                  e.status,
                                  context.colors,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BoardColumns extends StatelessWidget {
  final Widget flight;
  final Widget other;
  final Widget type;
  final Widget lead;
  final Widget status;

  const _BoardColumns({
    required this.flight,
    required this.other,
    required this.type,
    required this.lead,
    required this.status,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // The aircraft type gives way first on a narrow board.
      final showType = constraints.maxWidth >= 310;
      return Row(
        children: [
          Expanded(flex: 5, child: flight),
          const SizedBox(width: 4),
          SizedBox(width: 44, child: other),
          if (showType) ...[
            const SizedBox(width: 4),
            SizedBox(width: 38, child: type),
          ],
          const SizedBox(width: 4),
          SizedBox(width: 62, child: lead),
          const SizedBox(width: 4),
          Expanded(flex: 5, child: status),
        ],
      );
    },
  );
}

/// The airport from above, close enough to see who's on the ground.
class _GroundPanel extends ConsumerWidget {
  final Airport airport;

  const _GroundPanel({required this.airport});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flights = ref.watch(liveDataProvider).value?.flights ?? const [];
    final near = <FlightSummary>[
      for (final f in flights)
        if ((f.latitude - airport.latitude).abs() < 0.2 &&
            (f.longitude - airport.longitude).abs() < 0.3)
          f,
    ];
    return TabletPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelHeading(context.l10n.onTheGround),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 190,
              child: LiveMap(
                center: LatLng(airport.latitude, airport.longitude),
                zoom: 13,
                interactive: true,
                flights: near,
                onFlightTap: (f) => context.push('/flight/${f.callsign}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
