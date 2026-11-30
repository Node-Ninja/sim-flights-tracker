import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/flight.dart';
import '../../widgets/common.dart';

/// Airline details from `/airline/{icao}`, opened from a flight's number.
void showAirlineSheet(
  BuildContext context,
  Airline airline, {
  required String flightCallsign,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) =>
        _AirlineSheet(airline: airline, flightCallsign: flightCallsign),
  );
}

class _AirlineSheet extends StatelessWidget {
  final Airline airline;
  final String flightCallsign;

  const _AirlineSheet({required this.airline, required this.flightCallsign});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final facts = <(String, String)>[
      if (airline.callsign.isNotEmpty)
        (l10n.callsignLabel, airline.callsign.toUpperCase()),
      if (airline.icao.isNotEmpty) (l10n.icaoLabel, airline.icao),
      if (airline.iata.isNotEmpty && airline.iata != '-')
        (l10n.iataLabel, airline.iata),
      if (airline.country.isNotEmpty) (l10n.countryLabel, airline.country),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AirlineBadge(callsign: flightCallsign, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.airlineDetailsCaps,
                        style: AppText.eyebrow(
                          color: context.colors.tealBright,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        airline.name,
                        style: AppText.display(30, height: 1.05),
                      ),
                      if (airline.isVirtual) ...[
                        const SizedBox(height: 8),
                        Tag(l10n.virtualAirline),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  for (final (i, (label, value)) in facts.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: i < facts.length - 1
                            ? Border(
                                bottom: BorderSide(
                                  color: context.colors.hairline,
                                ),
                              )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: AppText.body(
                                13,
                                color: context.colors.textMuted,
                              ),
                            ),
                          ),
                          Text(
                            value,
                            style: AppText.mono(15, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
