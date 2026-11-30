import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../widgets/common.dart';
import '../airport/airport_screens.dart';
import '../control/control_widgets.dart';
import 'airport_boundaries.dart';

/// The sheet from tapping an airport on the map. [name] is shown until the
/// airport's own details have loaded.
void showAirportSheet(
  BuildContext context, {
  required String icao,
  required String name,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.82,
    ),
    builder: (sheet) => _AirportSheet(
      icao: icao,
      name: name,
      onOpen: () {
        Navigator.of(sheet).pop();
        context.push('/airport/$icao');
      },
    ),
  );
}

class _AirportSheet extends ConsumerWidget {
  final String icao;
  final String name;
  final VoidCallback onOpen;

  const _AirportSheet({
    required this.icao,
    required this.name,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final airport = ref.watch(airportProvider(icao)).value;
    final live = ref.watch(liveDataProvider).value;
    final flights = live?.flights ?? const [];
    final controllers = controllersAtAirport(
      icao,
      live?.activeControllers ?? const [],
    );
    final longest = airport == null || airport.runways.isEmpty
        ? null
        : airport.runways
              .map((r) => r.lengthFeet)
              .reduce((a, b) => a > b ? a : b);
    final place = [
      if (airport != null) ...[airport.municipality, airport.countryName],
      if (airport != null && airport.elevationFeet.isNotEmpty)
        l10n.elevationFt(airport.elevationFeet),
    ].where((s) => s.isNotEmpty).join(' · ');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(icao, style: AppText.display(32)),
                        if (airport != null && airport.iataCode.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: context.colors.dash),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              airport.iataCode,
                              style: AppText.mono(
                                12,
                                weight: FontWeight.w700,
                                color: context.colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      airport?.name ?? name,
                      style: AppText.body(15, weight: FontWeight.w600),
                    ),
                    if (place.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        place,
                        style: AppText.body(
                          13,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Readout(
                            l10n.arrivals,
                            '${flights.where((f) => f.arrival == icao).length}',
                            mono: true,
                          ),
                        ),
                        Expanded(
                          child: Readout(
                            l10n.departures,
                            '${flights.where((f) => f.departure == icao).length}',
                            mono: true,
                          ),
                        ),
                        Expanded(
                          child: Readout(
                            'Longest runway',
                            longest == null ? '—' : '${thousands(longest)} ft',
                            mono: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    MetarCard(metar: ref.watch(metarProvider(icao))),
                    const SizedBox(height: 20),
                    Text(
                      l10n.atcOnlineCaps,
                      style: AppText.eyebrow(color: context.colors.tealBright),
                    ),
                    if (controllers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l10n.noAtcOnline,
                          style: AppText.body(
                            14,
                            color: context.colors.textMuted,
                          ),
                        ),
                      )
                    else
                      for (final (i, c) in controllers.indexed)
                        ControllerRow(
                          controller: c,
                          showMark: true,
                          divider: i < controllers.length - 1,
                        ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: AppColors.onAccent,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: AppText.body(15, weight: FontWeight.w700),
              ),
              child: const Text('Open airport'),
            ),
          ],
        ),
      ),
    );
  }
}
