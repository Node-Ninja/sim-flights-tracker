import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/flight.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../core/settings.dart';
import '../../core/l10n.dart';

Color facilityColor(BuildContext context, Facility f) => switch (f) {
  Facility.delivery => context.colors.delivery,
  Facility.ground => context.colors.ground,
  Facility.tower => AppColors.coral,
  Facility.approach || Facility.departure => AppColors.teal,
  _ => context.colors.textSoft,
};

/// Small dot/ring in the facility's legend colour.
class FacilityMark extends StatelessWidget {
  final Facility facility;

  const FacilityMark(this.facility, {super.key});

  @override
  Widget build(BuildContext context) {
    final ring =
        facility == Facility.approach || facility == Facility.departure;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ring ? null : facilityColor(context, facility),
        border: ring
            ? Border.all(color: facilityColor(context, facility), width: 2)
            : null,
      ),
    );
  }
}

/// One controller row: callsign, place, and the frequency on a radio display.
class ControllerRow extends ConsumerWidget {
  final ControllerSummary controller;
  final bool showMark;
  final bool divider;

  const ControllerRow({
    super.key,
    required this.controller,
    this.showMark = false,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = placeNameFor(
      controller.callsign,
      ref.watch(airportIndexProvider).value,
      ref.watch(sectorsProvider).value,
    );
    return InkWell(
      onTap: () => showControllerSheet(context, controller),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: context.colors.hairline))
              : null,
        ),
        child: Row(
          children: [
            if (showMark) ...[
              FacilityMark(controller.facility),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      controller.callsign,
                      style: AppText.mono(15, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    showMark
                        ? facilityName(context.l10n, controller.facility)
                        : place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            FrequencyDisplay(frequencyLabel(controller.frequency)),
          ],
        ),
      ),
    );
  }
}

final controllerDetailsProvider =
    FutureProvider.family<ControllerDetails?, String>(
      (ref, callsign) => ref
          .read(sftApiProvider)
          .controller(callsign, ref.watch(networkProvider)),
    );

void showControllerSheet(BuildContext context, ControllerSummary controller) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _ControllerSheet(controller: controller),
  );
}

class _ControllerSheet extends ConsumerWidget {
  final ControllerSummary controller;

  const _ControllerSheet({required this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(controllerDetailsProvider(controller.callsign));
    final place = placeNameFor(
      controller.callsign,
      ref.watch(airportIndexProvider).value,
      ref.watch(sectorsProvider).value,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facilityName(
                          context.l10n,
                          controller.facility,
                        ).toUpperCase(),
                        style: AppText.eyebrow(
                          color: facilityColor(context, controller.facility),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          controller.callsign,
                          style: AppText.display(32),
                        ),
                      ),
                      Text(
                        place,
                        style: AppText.body(14, color: context.colors.textSoft),
                      ),
                    ],
                  ),
                ),
                FrequencyDisplay(
                  frequencyLabel(controller.frequency),
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 18),
            details.when(
              loading: () =>
                  const Padding(padding: EdgeInsets.all(16), child: Loading()),
              error: (e, _) => Text(
                describeError(context, e),
                style: AppText.body(13, color: context.colors.textMuted),
              ),
              data: (d) => d == null
                  ? Text(
                      context.l10n.noFurtherDetails,
                      style: AppText.body(13, color: context.colors.textMuted),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Readout(
                                context.l10n.controllerLabel,
                                d.name.isEmpty ? '—' : d.name,
                              ),
                            ),
                            if (d.logonTime != null)
                              Readout(
                                context.l10n.onlineSince,
                                ref
                                    .watch(timeFormatterProvider)
                                    .time(d.logonTime!),
                                mono: true,
                                align: CrossAxisAlignment.end,
                              ),
                          ],
                        ),
                        if (d.textAtis.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                            decoration: BoxDecoration(
                              color: context.colors.infoFill,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: context.colors.infoEdge,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.controllerInfo.toUpperCase(),
                                  style: AppText.eyebrow(
                                    color: context.colors.displayMuted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  d.textAtis.join('\n'),
                                  style: AppText.mono(
                                    12,
                                    color: context.colors.displayBody,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
