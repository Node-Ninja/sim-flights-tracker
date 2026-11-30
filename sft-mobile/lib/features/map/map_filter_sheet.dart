import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../widgets/common.dart';
import '../flights/flight_providers.dart';
import 'aircraft_category.dart';
import 'map_filter.dart';

void showMapFilterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // Phone width on tablets too, so the rows stay easy to scan.
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => const _MapFilterSheet(),
  );
}

/// "FL050", the way pilots and controllers say it.
String flightLevel(int level) => 'FL${level.toString().padLeft(3, '0')}';

String trafficGroupName(AppLocalizations l10n, TrafficGroup? group) =>
    switch (group) {
      null => l10n.filterAll,
      TrafficGroup.airliners => l10n.filterAirliners,
      TrafficGroup.lightGa => l10n.filterLightGa,
      TrafficGroup.helicopters => l10n.filterHelis,
    };

String flightPhaseName(AppLocalizations l10n, FlightPhase phase) =>
    switch (phase) {
      FlightPhase.onGround => l10n.phaseOnGround,
      FlightPhase.climbing => l10n.phaseClimbing,
      FlightPhase.cruising => l10n.phaseCruising,
      FlightPhase.descending => l10n.phaseDescending,
    };

/// The altitude part of a filter in a few words: "FL200 and above".
String altitudeRangeName(AppLocalizations l10n, int min, int max) {
  if (max >= MapFilter.ceiling) {
    return min == 0
        ? '${l10n.groundShort} – ${flightLevel(MapFilter.ceiling)}'
        : l10n.levelAndAbove(flightLevel(min));
  }
  if (min == 0) return l10n.levelBelow(flightLevel(max));
  return '${flightLevel(min)} – ${flightLevel(max)}';
}

/// One removable chip for each part of an active filter.
List<(String, MapFilter Function(MapFilter))> filterChips(
  AppLocalizations l10n,
  MapFilter filter,
) => [
  if (filter.group case final group?)
    (trafficGroupName(l10n, group), (f) => f.copyWith(group: () => null)),
  for (final type in filter.types)
    (type, (f) => f.copyWith(types: {...f.types}..remove(type))),
  for (final airline in filter.airlines)
    (airline, (f) => f.copyWith(airlines: {...f.airlines}..remove(airline))),
  if (filter.altitudeActive)
    (
      altitudeRangeName(l10n, filter.minLevel, filter.maxLevel),
      (f) => f.copyWith(minLevel: 0, maxLevel: MapFilter.ceiling),
    ),
  for (final phase in FlightPhase.values)
    if (filter.phases.contains(phase))
      (
        flightPhaseName(l10n, phase),
        (f) => f.copyWith(phases: {...f.phases}..remove(phase)),
      ),
];

/// The square button beside the map search; teal with a count while a
/// filter is on.
class MapFilterButton extends ConsumerWidget {
  const MapFilterButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hidden ATC counts too, or the map loses its sectors with no sign why.
    final count = ref.watch(
      mapFilterProvider.select(
        (s) => s.filter.activeCount + (s.filter.showAtc ? 0 : 1),
      ),
    );
    final on = count > 0;
    final l10n = context.l10n;
    return Tooltip(
      message: l10n.filtersLabel,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: on
                ? Color.alphaBlend(
                    AppColors.teal.withValues(alpha: 0.22),
                    context.colors.panel,
                  )
                : context.colors.panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: on ? AppColors.teal : context.colors.outline,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            elevation: 0,
            shadowColor: context.colors.shadow,
            child: InkWell(
              onTap: () => showMapFilterSheet(context),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.filter_list,
                  color: on ? context.colors.tealBright : context.colors.text,
                  semanticLabel: on
                      ? l10n.filtersActive('$count')
                      : l10n.filtersLabel,
                ),
              ),
            ),
          ),
          if (on)
            Positioned(
              top: -6,
              right: -6,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.coral,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: AppText.body(
                      11,
                      weight: FontWeight.w700,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Under the search while ATC is switched off in the filters; a tap brings
/// it back.
class AtcHiddenChip extends ConsumerWidget {
  const AtcHiddenChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(
      mapFilterProvider.select((s) => !s.filter.showAtc),
    );
    if (!hidden) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.showAtcAgain,
      excludeSemantics: true,
      child: Material(
        color: context.colors.panel,
        shape: StadiumBorder(side: BorderSide(color: AppColors.teal)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ref
              .read(mapFilterProvider.notifier)
              .update((f) => f.copyWith(showAtc: true)),
          child: Container(
            height: 34,
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Text(
                  l10n.atcHidden,
                  style: AppText.body(
                    13,
                    weight: FontWeight.w600,
                    color: context.colors.tealBright,
                  ),
                ),
                Icon(Icons.close, size: 15, color: context.colors.tealBright),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Under the search while a filter is on: a chip per part of it, and how
/// many flights are left. Takes the legend's place.
class ActiveFilterBar extends ConsumerWidget {
  const ActiveFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(mapFilterProvider.select((s) => s.filter));
    final traffic = ref.watch(filteredTrafficProvider);
    if (traffic == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final notifier = ref.read(mapFilterProvider.notifier);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (label, remove) in filterChips(l10n, filter))
          Semantics(
            button: true,
            label: l10n.removeFilter(label),
            excludeSemantics: true,
            child: Material(
              color: context.colors.panel,
              shape: StadiumBorder(side: BorderSide(color: AppColors.teal)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => notifier.update(remove),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Text(
                        label,
                        style: AppText.body(
                          13,
                          weight: FontWeight.w600,
                          color: context.colors.tealBright,
                        ),
                      ),
                      Icon(
                        Icons.close,
                        size: 15,
                        color: context.colors.tealBright,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        GestureDetector(
          onTap: () => showMapFilterSheet(context),
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: context.colors.panel.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  thousands(traffic.flights.length),
                  style: AppText.mono(12, weight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.filterShownOf(thousands(traffic.total)),
                  style: AppText.body(
                    12,
                    weight: FontWeight.w500,
                    color: context.colors.textSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapFilterSheet extends ConsumerStatefulWidget {
  const _MapFilterSheet();

  @override
  ConsumerState<_MapFilterSheet> createState() => _MapFilterSheetState();
}

class _MapFilterSheetState extends ConsumerState<_MapFilterSheet> {
  final _typeQuery = TextEditingController();
  final _airlineQuery = TextEditingController();
  final _presetName = TextEditingController();
  bool _naming = false;
  final _typeResults = GlobalKey();
  final _airlineResults = GlobalKey();

  // The slider's position while it's dragged; saved when it's let go.
  RangeValues? _dragging;

  @override
  void dispose() {
    _typeQuery.dispose();
    _airlineQuery.dispose();
    _presetName.dispose();
    super.dispose();
  }

  /// Redraws for a new search and scrolls its results up into view, clear
  /// of the keyboard.
  void _searched(GlobalKey results) {
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = results.currentContext;
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 200),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  MapFilterNotifier get _notifier => ref.read(mapFilterProvider.notifier);

  void _addType(String raw, List<(String, int)> matches) {
    final type = matches.firstOrNull?.$1 ?? normalizeType(raw);
    if (type == null) return;
    _notifier.update((f) => f.copyWith(types: {...f.types, type}));
    _typeQuery.clear();
    setState(() {});
  }

  void _addAirline(String raw, List<(String, int)> matches) {
    final q = raw.trim().toUpperCase();
    final airline =
        matches.firstOrNull?.$1 ??
        (RegExp(r'^[A-Z]{3}$').hasMatch(q) ? q : null);
    if (airline == null) return;
    _notifier.update((f) => f.copyWith(airlines: {...f.airlines, airline}));
    _airlineQuery.clear();
    setState(() {});
  }

  void _savePreset() {
    final name = _presetName.text.trim();
    if (name.isEmpty) return;
    _notifier.savePreset(name);
    FocusScope.of(context).unfocus();
    setState(() => _naming = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(mapFilterProvider);
    final filter = state.filter;
    final flights =
        ref.watch(liveDataProvider).value?.flights ?? const <FlightSummary>[];
    final phases = ref.watch(flightPhasesProvider);
    int count(MapFilter f) =>
        flights.where((x) => f.matches(x, phases[x.callsign])).length;

    // Counts for each choice, given the rest of the filter.
    List<(String, int)> tally(
      MapFilter base,
      String? Function(FlightSummary) key,
    ) {
      final counts = <String, int>{};
      for (final f in flights) {
        if (!base.matches(f, phases[f.callsign])) continue;
        if (key(f) case final k?) counts[k] = (counts[k] ?? 0) + 1;
      }
      return counts.entries
          .map((e) => (e.key, e.value))
          .sorted((a, b) => b.$2.compareTo(a.$2));
    }

    final typeCounts = tally(
      filter.copyWith(types: const {}),
      (f) => normalizeType(f.aircraftType),
    );
    final typeQ = _typeQuery.text.trim().toUpperCase();
    final typeMatches = typeQ.isEmpty
        ? const <(String, int)>[]
        : typeCounts.where((t) => t.$1.startsWith(typeQ)).take(8).toList();
    final typeChips = typeQ.isEmpty
        ? [
            for (final t in filter.types)
              (t, typeCounts.firstWhereOrNull((c) => c.$1 == t)?.$2 ?? 0),
            ...typeCounts
                .where((t) => !filter.types.contains(t.$1))
                .take(filter.types.length >= 6 ? 0 : 6 - filter.types.length),
          ]
        : typeMatches;

    final airlineCounts = tally(
      filter.copyWith(airlines: const {}),
      (f) => airlineIcao(f.callsign),
    );
    final airlineQ = _airlineQuery.text.trim().toUpperCase();
    final airlineMatches = airlineQ.isEmpty
        ? const <(String, int)>[]
        : airlineCounts
              .where((a) => a.$1.startsWith(airlineQ))
              .take(6)
              .toList();
    final airlineChips = airlineQ.isEmpty
        ? [
            for (final a in filter.airlines)
              (a, airlineCounts.firstWhereOrNull((c) => c.$1 == a)?.$2 ?? 0),
          ]
        : airlineMatches;

    final range =
        _dragging ??
        RangeValues(filter.minLevel.toDouble(), filter.maxLevel.toDouble());
    final shown = count(filter);
    final height = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterMapTitle,
                      style: AppText.display(30),
                    ),
                  ),
                  TextButton(
                    onPressed: filter.isActive ? _notifier.reset : null,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.tealBright,
                      textStyle: AppText.body(14, weight: FontWeight.w600),
                    ),
                    child: Text(l10n.filterResetAll),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  if (state.presets.isNotEmpty) ...[
                    _Heading(l10n.filterPresets),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in state.presets)
                          _PresetChip(
                            preset: p,
                            onApply: () => _notifier.apply(p),
                            onDelete: () => _notifier.deletePreset(p),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                  ],
                  _Heading(l10n.filterWhatToShow),
                  Row(
                    spacing: 8,
                    children: [
                      for (final group in [null, ...TrafficGroup.values])
                        Expanded(
                          child: _QuickPick(
                            group: group,
                            label: trafficGroupName(l10n, group),
                            count: count(filter.copyWith(group: () => group)),
                            selected: filter.group == group,
                            onTap: () => _notifier.update(
                              (f) => f.copyWith(group: () => group),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _Heading(l10n.filterAircraftType, trailing: l10n.flyingNow),
                  SearchField(
                    hint: l10n.filterTypeHint,
                    controller: _typeQuery,
                    onChanged: (_) => _searched(_typeResults),
                    onSubmitted: (q) => _addType(q, typeMatches),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    key: _typeResults,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (type, n) in typeChips)
                        _CountChip(
                          code: type,
                          subtitle: _TypeName(type: type, count: n),
                          selected: filter.types.contains(type),
                          onTap: () {
                            _notifier.update(
                              (f) => f.copyWith(
                                types: f.types.contains(type)
                                    ? ({...f.types}..remove(type))
                                    : {...f.types, type},
                              ),
                            );
                            if (typeQ.isNotEmpty) {
                              _typeQuery.clear();
                              FocusScope.of(context).unfocus();
                              setState(() {});
                            }
                          },
                        ),
                      if (typeQ.isNotEmpty && typeMatches.isEmpty)
                        _NoMatch(
                          label: normalizeType(typeQ) == null
                              ? l10n.nothingFlyingMatches(typeQ)
                              : l10n.filterAddCode(normalizeType(typeQ)!),
                          onTap: normalizeType(typeQ) == null
                              ? null
                              : () => _addType(typeQ, const []),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _Heading(l10n.filterAirline),
                  SearchField(
                    hint: l10n.filterAirlineHint,
                    controller: _airlineQuery,
                    onChanged: (_) => _searched(_airlineResults),
                    onSubmitted: (q) => _addAirline(q, airlineMatches),
                  ),
                  if (airlineChips.isNotEmpty ||
                      (airlineQ.isNotEmpty && airlineMatches.isEmpty)) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      key: _airlineResults,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (icao, n) in airlineChips)
                          _CountChip(
                            code: icao,
                            subtitle: _AirlineName(icao: icao, count: n),
                            selected: filter.airlines.contains(icao),
                            onTap: () {
                              _notifier.update(
                                (f) => f.copyWith(
                                  airlines: f.airlines.contains(icao)
                                      ? ({...f.airlines}..remove(icao))
                                      : {...f.airlines, icao},
                                ),
                              );
                              if (airlineQ.isNotEmpty) {
                                _airlineQuery.clear();
                                FocusScope.of(context).unfocus();
                                setState(() {});
                              }
                            },
                          ),
                        if (airlineQ.isNotEmpty && airlineMatches.isEmpty)
                          _NoMatch(
                            label: RegExp(r'^[A-Z]{3}$').hasMatch(airlineQ)
                                ? l10n.filterAddCode(airlineQ)
                                : l10n.nothingFlyingMatches(airlineQ),
                            onTap: RegExp(r'^[A-Z]{3}$').hasMatch(airlineQ)
                                ? () => _addAirline(airlineQ, const [])
                                : null,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  _Heading(
                    l10n.filterAltitude,
                    trailing: altitudeRangeName(
                      l10n,
                      range.start.round(),
                      range.end.round(),
                    ),
                    trailingStrong: true,
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      activeTrackColor: AppColors.teal,
                      inactiveTrackColor: context.colors.outline,
                      thumbColor: AppColors.teal,
                      overlayColor: AppColors.teal.withValues(alpha: 0.16),
                      showValueIndicator: ShowValueIndicator.never,
                      rangeTickMarkShape: const RoundRangeSliderTickMarkShape(
                        tickMarkRadius: 0,
                      ),
                    ),
                    child: RangeSlider(
                      values: range,
                      min: 0,
                      max: MapFilter.ceiling.toDouble(),
                      divisions: MapFilter.ceiling ~/ 10,
                      labels: RangeLabels(
                        flightLevel(range.start.round()),
                        flightLevel(range.end.round()),
                      ),
                      semanticFormatterCallback: (v) =>
                          v == 0 ? l10n.groundShort : flightLevel(v.round()),
                      onChanged: (v) => setState(() => _dragging = v),
                      onChangeEnd: (v) {
                        _notifier.update(
                          (f) => f.copyWith(
                            minLevel: v.start.round(),
                            maxLevel: v.end.round(),
                          ),
                        );
                        setState(() => _dragging = null);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final label in [
                          l10n.groundShort,
                          flightLevel(100),
                          flightLevel(200),
                          flightLevel(300),
                          flightLevel(450),
                        ])
                          Text(
                            label,
                            style: AppText.mono(
                              11,
                              color: context.colors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  _Heading(l10n.filterPhase),
                  Row(
                    spacing: 6,
                    children: [
                      for (final phase in FlightPhase.values)
                        Expanded(
                          child: _Toggle(
                            label: flightPhaseName(l10n, phase),
                            selected: filter.phases.contains(phase),
                            onTap: () => _notifier.update(
                              (f) => f.copyWith(
                                phases: f.phases.contains(phase)
                                    ? ({...f.phases}..remove(phase))
                                    : {...f.phases, phase},
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _Heading(l10n.filterAlsoOnMap),
                  _SwitchRow(
                    title: l10n.filterAtcLayer,
                    subtitle: l10n.filterAtcLayerNote,
                    value: filter.showAtc,
                    onChanged: (v) =>
                        _notifier.update((f) => f.copyWith(showAtc: v)),
                  ),
                  _SwitchRow(
                    title: l10n.filterFade,
                    subtitle: l10n.filterFadeNote,
                    value: filter.fadeOthers,
                    onChanged: (v) =>
                        _notifier.update((f) => f.copyWith(fadeOthers: v)),
                  ),
                ],
              ),
            ),
            // While a search is typed, the keyboard needs the room more.
            if (keyboard == 0 || _naming)
              Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  14 +
                      (keyboard > 0 ? 0 : MediaQuery.paddingOf(context).bottom),
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: context.colors.hairline),
                  ),
                ),
                child: _naming
                    ? Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _presetName,
                              autofocus: true,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _savePreset(),
                              style: AppText.body(15),
                              decoration: InputDecoration(
                                hintText: l10n.presetNameHint,
                                fillColor: context.colors.surface,
                              ),
                            ),
                          ),
                          _FooterButton(
                            label: l10n.saveLabel,
                            primary: true,
                            onPressed: _savePreset,
                          ),
                          IconButton(
                            tooltip: l10n.closeLabel,
                            onPressed: () => setState(() => _naming = false),
                            icon: Icon(
                              Icons.close,
                              color: context.colors.textSoft,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        spacing: 10,
                        children: [
                          _FooterButton(
                            label: l10n.filterSavePreset,
                            onPressed: filter.isActive
                                ? () {
                                    _presetName.text = filterChips(
                                      l10n,
                                      filter,
                                    ).map((c) => c.$1).take(3).join(' · ');
                                    setState(() => _naming = true);
                                  }
                                : null,
                          ),
                          Expanded(
                            child: _FooterButton(
                              label: l10n.filterShowFlights(thousands(shown)),
                              primary: true,
                              onPressed: () => Navigator.of(context).pop(),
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

class _Heading extends StatelessWidget {
  final String text;
  final String? trailing;
  final bool trailingStrong;

  const _Heading(this.text, {this.trailing, this.trailingStrong = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: AppText.display(17).copyWith(letterSpacing: 0.6),
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: trailingStrong
                ? AppText.mono(
                    13,
                    weight: FontWeight.w700,
                    color: context.colors.tealBright,
                  )
                : AppText.body(12, color: context.colors.textMuted),
          ),
      ],
    ),
  );
}

/// Colours shared by the sheet's choices: teal when picked.
extension on BuildContext {
  Color choiceFill(bool selected) => selected
      ? Color.alphaBlend(AppColors.teal.withValues(alpha: 0.18), colors.surface)
      : colors.surface;

  Color choiceEdge(bool selected) => selected ? AppColors.teal : colors.outline;
}

class _QuickPick extends StatelessWidget {
  final TrafficGroup? group;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _QuickPick({
    required this.group,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? context.colors.tealBright : context.colors.textSoft;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: context.choiceFill(selected),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.choiceEdge(selected), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 92,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: switch (group) {
                    null => Icon(Icons.public, size: 22, color: ink),
                    TrafficGroup.airliners => _Silhouette(
                      AircraftCategory.narrowBody,
                      ink,
                    ),
                    TrafficGroup.lightGa => _Silhouette(
                      AircraftCategory.piston,
                      ink,
                    ),
                    TrafficGroup.helicopters => _Silhouette(
                      AircraftCategory.helicopter,
                      ink,
                    ),
                  },
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: AppText.body(
                          13,
                          weight: FontWeight.w600,
                          color: selected
                              ? context.colors.tealBright
                              : context.colors.text,
                        ),
                      ),
                    ),
                    Text(
                      thousands(count),
                      style: AppText.mono(12, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The map's own aircraft silhouette, as an icon.
class _Silhouette extends StatelessWidget {
  final AircraftCategory category;
  final Color color;

  const _Silhouette(this.category, this.color);

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SilhouettePainter(category, color));
}

class _SilhouettePainter extends CustomPainter {
  final AircraftCategory category;
  final Color color;

  _SilhouettePainter(this.category, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawPath(silhouette(category), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) =>
      old.category != category || old.color != color;
}

class _CountChip extends StatelessWidget {
  final String code;
  final Widget subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _CountChip({
    required this.code,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: context.choiceFill(selected),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.choiceEdge(selected)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                code,
                style: AppText.mono(
                  13,
                  weight: FontWeight.w700,
                  color: selected
                      ? context.colors.tealBright
                      : context.colors.text,
                ),
              ),
              subtitle,
            ],
          ),
        ),
      ),
    ),
  );
}

class _TypeName extends ConsumerWidget {
  final String type;
  final int count;

  const _TypeName({required this.type, required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(aircraftProvider(type)).value?.model ?? '';
    return _Subtitle(model.isEmpty ? '$count' : '$model · $count');
  }
}

class _AirlineName extends ConsumerWidget {
  final String icao;
  final int count;

  const _AirlineName({required this.icao, required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(airlineProvider(icao)).value?.name ?? '';
    return _Subtitle(name.isEmpty ? '$count' : '$name · $count');
  }
}

class _Subtitle extends StatelessWidget {
  final String text;

  const _Subtitle(this.text);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 180),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.body(12, color: context.colors.textMuted),
    ),
  );
}

/// What a search found nothing for: a code that could be added anyway, or
/// a note that nothing matches.
class _NoMatch extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _NoMatch({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => onTap == null
      ? Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            style: AppText.body(13, color: context.colors.textMuted),
          ),
        )
      : ActionChip(
          onPressed: onTap,
          avatar: Icon(Icons.add, size: 16, color: context.colors.tealBright),
          label: Text(label),
          labelStyle: AppText.body(
            13,
            weight: FontWeight.w600,
            color: context.colors.tealBright,
          ),
          backgroundColor: context.colors.surface,
          side: BorderSide(color: context.colors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
}

class _Toggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Toggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: context.choiceFill(selected),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.choiceEdge(selected)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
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
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: AppText.body(14, weight: FontWeight.w500)),
                Text(
                  subtitle,
                  style: AppText.body(12, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
}

class _PresetChip extends StatelessWidget {
  final MapFilterPreset preset;
  final VoidCallback onApply;
  final VoidCallback onDelete;

  const _PresetChip({
    required this.preset,
    required this.onApply,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: context.colors.outline),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onApply,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(
                  Icons.bookmark_outline,
                  size: 16,
                  color: context.colors.tealBright,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text(
                    preset.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.deletePreset(preset.name),
          visualDensity: VisualDensity.compact,
          onPressed: onDelete,
          icon: Icon(Icons.close, size: 16, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

class _FooterButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback? onPressed;

  const _FooterButton({
    required this.label,
    this.primary = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final text = AppText.body(primary ? 15 : 14, weight: FontWeight.w700);
    return primary
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.onAccent,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: shape,
              textStyle: text,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.text,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              side: BorderSide(color: context.colors.outline),
              shape: shape,
              textStyle: text,
            ),
            child: Text(label),
          );
  }
}
