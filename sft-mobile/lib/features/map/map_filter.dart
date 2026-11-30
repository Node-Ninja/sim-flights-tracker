import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/settings.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../data/sft_api.dart';
import 'aircraft_category.dart';

/// The quick picks at the top of the filter sheet, from the filed type.
enum TrafficGroup {
  airliners,
  lightGa,
  helicopters;

  // Turboprops that are general aviation rather than airline equipment.
  static const _gaTurboprops = {
    'PC12', 'C208', 'TBM7', 'TBM8', 'TBM9', 'BE20', 'BE30', 'BE9L', //
    'BE99', 'P180', 'PAY3',
  };
  // Military transports, which fit neither.
  static const _militaryTurboprops = {'C130', 'C30J', 'A400', 'C295', 'CN35'};

  static final _cache = <String, TrafficGroup?>{};

  /// The group a filed type such as "B738/L" belongs to, if any; business
  /// jets, military and unknown types only show under All.
  static TrafficGroup? of(String? rawType) {
    final type = normalizeType(rawType);
    if (type == null) return null;
    return _cache.putIfAbsent(type, () {
      return switch (AircraftCategory.fromType(type)) {
        AircraftCategory.heavyQuad ||
        AircraftCategory.wideTwin ||
        AircraftCategory.narrowBody ||
        AircraftCategory.regionalJet => airliners,
        AircraftCategory.turboprop when _gaTurboprops.contains(type) => lightGa,
        AircraftCategory.turboprop when _militaryTurboprops.contains(type) =>
          null,
        AircraftCategory.turboprop => airliners,
        AircraftCategory.piston => lightGa,
        AircraftCategory.helicopter => helicopters,
        _ => null,
      };
    });
  }
}

enum FlightPhase { onGround, climbing, cruising, descending }

/// What the map shows. Every part left empty lets everything through.
class MapFilter {
  /// Flight levels on the altitude slider; the top end means "and above".
  static const ceiling = 450;

  final TrafficGroup? group;

  /// ICAO type designators, e.g. "A20N".
  final Set<String> types;

  /// Airline ICAO codes, matched against the callsign's prefix.
  final Set<String> airlines;
  final int minLevel;
  final int maxLevel;
  final Set<FlightPhase> phases;

  /// Sector outlines, approach rings, airport stations and boundaries.
  final bool showAtc;

  /// Draws flights that don't match as faint planes instead of hiding them.
  final bool fadeOthers;

  const MapFilter({
    this.group,
    this.types = const {},
    this.airlines = const {},
    this.minLevel = 0,
    this.maxLevel = ceiling,
    this.phases = const {},
    this.showAtc = true,
    this.fadeOthers = false,
  });

  bool get altitudeActive => minLevel > 0 || maxLevel < ceiling;

  /// One per chip on the map.
  int get activeCount =>
      (group == null ? 0 : 1) +
      types.length +
      airlines.length +
      (altitudeActive ? 1 : 0) +
      phases.length;

  bool get isActive => activeCount > 0;

  /// The same choices of what to show, with the display options kept.
  MapFilter cleared() => MapFilter(showAtc: showAtc, fadeOthers: fadeOthers);

  bool matches(FlightSummary f, FlightPhase? phase) {
    if (group != null && TrafficGroup.of(f.aircraftType) != group) {
      return false;
    }
    if (types.isNotEmpty && !types.contains(normalizeType(f.aircraftType))) {
      return false;
    }
    if (airlines.isNotEmpty && !airlines.contains(airlineIcao(f.callsign))) {
      return false;
    }
    if (minLevel > 0 && f.altitude < minLevel * 100) return false;
    if (maxLevel < ceiling && f.altitude > maxLevel * 100) return false;
    if (phases.isNotEmpty && !phases.contains(phase)) return false;
    return true;
  }

  MapFilter copyWith({
    TrafficGroup? Function()? group,
    Set<String>? types,
    Set<String>? airlines,
    int? minLevel,
    int? maxLevel,
    Set<FlightPhase>? phases,
    bool? showAtc,
    bool? fadeOthers,
  }) => MapFilter(
    group: group == null ? this.group : group(),
    types: types ?? this.types,
    airlines: airlines ?? this.airlines,
    minLevel: minLevel ?? this.minLevel,
    maxLevel: maxLevel ?? this.maxLevel,
    phases: phases ?? this.phases,
    showAtc: showAtc ?? this.showAtc,
    fadeOthers: fadeOthers ?? this.fadeOthers,
  );

  Map<String, Object?> toJson() => {
    'group': group?.name,
    'types': types.toList(),
    'airlines': airlines.toList(),
    'minLevel': minLevel,
    'maxLevel': maxLevel,
    'phases': [for (final p in phases) p.name],
    'showAtc': showAtc,
    'fadeOthers': fadeOthers,
  };

  factory MapFilter.fromJson(Map<String, Object?> json) {
    Set<String> strings(Object? v) =>
        v is List ? {for (final s in v) '$s'} : const {};
    final min = json['minLevel'];
    final max = json['maxLevel'];
    return MapFilter(
      group: TrafficGroup.values.asNameMap()[json['group']],
      types: strings(json['types']),
      airlines: strings(json['airlines']),
      minLevel: min is int ? min.clamp(0, ceiling) : 0,
      maxLevel: max is int ? max.clamp(0, ceiling) : ceiling,
      phases: {
        for (final name in strings(json['phases']))
          ?FlightPhase.values.asNameMap()[name],
      },
      showAtc: json['showAtc'] != false,
      fadeOthers: json['fadeOthers'] == true,
    );
  }
}

class MapFilterPreset {
  final String name;
  final MapFilter filter;

  const MapFilterPreset(this.name, this.filter);
}

class MapFilterState {
  final MapFilter filter;
  final List<MapFilterPreset> presets;

  const MapFilterState(this.filter, this.presets);
}

final mapFilterProvider = NotifierProvider<MapFilterNotifier, MapFilterState>(
  MapFilterNotifier.new,
);

/// The map's filter and saved presets, kept across launches.
class MapFilterNotifier extends Notifier<MapFilterState> {
  static const _filterKey = 'map.filter';
  static const _presetsKey = 'map.filterPresets';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  MapFilterState build() {
    MapFilter filter = const MapFilter();
    final presets = <MapFilterPreset>[];
    try {
      final raw = _prefs.getString(_filterKey);
      if (raw != null) {
        filter = MapFilter.fromJson(jsonDecode(raw) as Map<String, Object?>);
      }
      final list = _prefs.getString(_presetsKey);
      if (list != null) {
        for (final p in jsonDecode(list) as List) {
          if (p case {'name': final String name, 'filter': final Map f}) {
            presets.add(
              MapFilterPreset(
                name,
                MapFilter.fromJson(f.cast<String, Object?>()),
              ),
            );
          }
        }
      }
    } on FormatException {
      // A damaged save starts over rather than breaking the map.
    } on TypeError {
      // As above.
    }
    return MapFilterState(filter, presets);
  }

  void set(MapFilter filter) {
    _prefs.setString(_filterKey, jsonEncode(filter.toJson()));
    state = MapFilterState(filter, state.presets);
  }

  void update(MapFilter Function(MapFilter) change) =>
      set(change(state.filter));

  void reset() => set(state.filter.cleared());

  /// Saves the current filter under [name], replacing a preset of that name.
  void savePreset(String name) {
    final presets = [
      for (final p in state.presets)
        if (p.name != name) p,
      MapFilterPreset(name, state.filter),
    ];
    _savePresets(presets);
  }

  void deletePreset(MapFilterPreset preset) =>
      _savePresets([...state.presets]..remove(preset));

  /// Applies a preset's choices, keeping the current display options.
  void apply(MapFilterPreset preset) => set(
    preset.filter.copyWith(
      showAtc: state.filter.showAtc,
      fadeOthers: state.filter.fadeOthers,
    ),
  );

  void _savePresets(List<MapFilterPreset> presets) {
    _prefs.setString(
      _presetsKey,
      jsonEncode([
        for (final p in presets) {'name': p.name, 'filter': p.filter.toJson()},
      ]),
    );
    state = MapFilterState(state.filter, presets);
  }
}

/// Each flight's last altitude sample, for working out whether it's climbing
/// or descending between refreshes.
class _ClimbHistory {
  final _samples =
      <String, (int altitude, double lat, double lon, DateTime at)>{};
  final _rates = <String, double>{};
  DateTime? _last;
  SimNetwork? _network;

  void update(LiveData live, SimNetwork network) {
    if (network != _network) {
      _samples.clear();
      _rates.clear();
      _network = network;
    }
    if (live.fetchedAt == _last) return;
    _last = live.fetchedAt;
    final seen = <String>{};
    for (final f in live.flights) {
      seen.add(f.callsign);
      final previous = _samples[f.callsign];
      // An unchanged position is the same report served again, not a level
      // flight, so it keeps the rate from the last real change.
      if (previous != null &&
          previous.$2 == f.latitude &&
          previous.$3 == f.longitude) {
        continue;
      }
      if (previous != null) {
        final minutes =
            live.fetchedAt.difference(previous.$4).inMilliseconds / 60000;
        if (minutes > 0 && minutes < 3) {
          _rates[f.callsign] = (f.altitude - previous.$1) / minutes;
        } else {
          _rates.remove(f.callsign);
        }
      }
      _samples[f.callsign] = (
        f.altitude,
        f.latitude,
        f.longitude,
        live.fetchedAt,
      );
    }
    _samples.removeWhere((callsign, _) => !seen.contains(callsign));
    _rates.removeWhere((callsign, _) => !seen.contains(callsign));
  }

  /// Feet per minute, once the flight has been seen twice.
  double? rate(String callsign) => _rates[callsign];
}

final _climbHistoryProvider = Provider((ref) => _ClimbHistory());

/// Below this ground speed a flight counts as on the ground.
const _groundSpeed = 50;
const _levelRate = 300;

FlightPhase flightPhase(
  FlightSummary f,
  double? rate,
  Map<String, AirportRef>? airports,
) {
  if (f.groundspeed < _groundSpeed) return FlightPhase.onGround;
  if (rate != null) {
    if (rate > _levelRate) return FlightPhase.climbing;
    if (rate < -_levelRate) return FlightPhase.descending;
    return FlightPhase.cruising;
  }
  // Seen once so far: low down, nearer the departure is a climb and nearer
  // the destination a descent.
  if (f.altitude < 18000) {
    final from = airports?[f.departure?.toUpperCase()];
    final to = airports?[f.arrival?.toUpperCase()];
    if (from != null && to != null) {
      final toFrom = distanceNm(
        f.latitude,
        f.longitude,
        from.latitude,
        from.longitude,
      );
      final toDestination = distanceNm(
        f.latitude,
        f.longitude,
        to.latitude,
        to.longitude,
      );
      return toFrom < toDestination
          ? FlightPhase.climbing
          : FlightPhase.descending;
    }
  }
  return FlightPhase.cruising;
}

/// Every live flight's phase, by callsign.
final flightPhasesProvider = Provider<Map<String, FlightPhase>>((ref) {
  final live = ref.watch(liveDataProvider).value;
  if (live == null) return const {};
  final history = ref.watch(_climbHistoryProvider)
    ..update(live, ref.watch(networkProvider));
  final airports = ref.watch(airportIndexProvider).value;
  return {
    for (final f in live.flights)
      f.callsign: flightPhase(f, history.rate(f.callsign), airports),
  };
});

/// The live flights that pass the map filter, or null when it lets
/// everything through.
class FilteredTraffic {
  final List<FlightSummary> flights;
  final Set<String> callsigns;
  final int total;

  const FilteredTraffic(this.flights, this.callsigns, this.total);
}

final filteredTrafficProvider = Provider<FilteredTraffic?>((ref) {
  final filter = ref.watch(mapFilterProvider.select((s) => s.filter));
  if (!filter.isActive) return null;
  final all = ref.watch(liveDataProvider).value?.flights ?? const [];
  final phases = filter.phases.isEmpty
      ? const <String, FlightPhase>{}
      : ref.watch(flightPhasesProvider);
  final flights = [
    for (final f in all)
      if (filter.matches(f, phases[f.callsign])) f,
  ];
  return FilteredTraffic(flights, {
    for (final f in flights) f.callsign,
  }, all.length);
});
