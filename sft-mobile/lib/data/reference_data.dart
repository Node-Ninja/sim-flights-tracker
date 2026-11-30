import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/geo.dart';
import 'models/airport.dart';
import 'models/json.dart';

/// An FIR boundary from the bundled `firs.geojson.json`.
class Sector {
  final String icao;
  final String name;
  final String boundary;
  final String? callsign;
  final double labelLat;
  final double labelLon;

  /// Outer ring of the first polygon, as (lat, lon).
  final List<(double, double)> ring;

  const Sector({
    required this.icao,
    required this.name,
    required this.boundary,
    this.callsign,
    required this.labelLat,
    required this.labelLon,
    required this.ring,
  });

  static final _parentSuffix = RegExp(r'\s+-\s+[^()]*$');
  static final _frequencies = RegExp(r'(\s+\(?\d{3}\.\d+\*?\)?)+\s*$');
  static final _unitWord = RegExp(
    r'\b(ACC|Radar|Radio|Oceanic|Control|Cent(er|re)|TMA|Information|sector)\b',
    caseSensitive: false,
  );

  /// The name for a map label: "Johannesburg Control", "Langen Radar
  /// (Hamm)". The file's names can carry frequencies ("Brisbane (Barra)
  /// 123.8* (120.15)") and their parent unit ("... - Langen"); both are
  /// dropped, and "Control" is added unless the name already says what
  /// the unit is.
  String get labelName {
    final clean = name
        .replaceFirst(_parentSuffix, '')
        .replaceFirst(_frequencies, '')
        .trim();
    return _unitWord.hasMatch(clean) ? clean : '$clean Control';
  }
}

/// Airports keyed by ident and by ICAO/GPS code.
final airportIndexProvider = FutureProvider<Map<String, AirportRef>>((
  ref,
) async {
  final raw = await rootBundle.loadString(
    'assets/data/simflightstracker.airports.json',
  );
  return Isolate.run(() => _parseAirports(raw), debugName: 'parseAirports');
});

final sectorsProvider = FutureProvider<List<Sector>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/firs.geojson.json');
  return Isolate.run(() => _parseSectors(raw), debugName: 'parseSectors');
});

Map<String, AirportRef> _parseAirports(String raw) {
  final index = <String, AirportRef>{};
  for (final item in jsonDecode(raw) as List) {
    final json = item as Map<String, dynamic>;
    final airport = AirportRef(
      str(json['ident']),
      str(json['name']),
      decimal(json['latitude_deg']),
      decimal(json['longitude_deg']),
    );
    index[airport.ident] = airport;
    final gps = str(json['gps_code']);
    if (gps.isNotEmpty) index.putIfAbsent(gps, () => airport);
  }
  return index;
}

List<Sector> _parseSectors(String raw) {
  final sectors = <Sector>[];
  for (final item in jsonDecode(raw) as List) {
    final json = item as Map<String, dynamic>;
    final coords = (json['feature'] as Map?)?['geometry']?['coordinates'];
    if (coords is! List ||
        coords.isEmpty ||
        coords[0] is! List ||
        (coords[0] as List).isEmpty) {
      continue;
    }
    final ring = <(double, double)>[
      for (final point in (coords[0] as List)[0] as List)
        fromWebMercator(decimal((point as List)[0]), decimal(point[1])),
    ];
    final label = fromWebMercator(decimal(json['lon']), decimal(json['lat']));
    sectors.add(
      Sector(
        icao: str(json['icao']),
        name: str(json['name']),
        boundary: str(json['boundary']),
        callsign: strOrNull(json['callsign']),
        labelLat: label.$1,
        labelLon: label.$2,
        ring: ring,
      ),
    );
  }
  return sectors;
}

/// Finds the sector for a CTR/FSS callsign, the way the original app did:
/// strip the suffix and any numeric part, then match callsign or boundary.
Sector? sectorForCallsign(String callsign, List<Sector> sectors) {
  var key = callsign
      .replaceAll('_CTR', '')
      .replaceAll('_FSS', '')
      .replaceAll(RegExp(r'_\d+'), '');
  final boundary = key.replaceAll('_', '-');
  for (final s in sectors) {
    if (s.callsign == key || s.boundary == boundary) return s;
  }
  key = callsign.split('_').first;
  for (final s in sectors) {
    if (s.icao == key) return s;
  }
  return null;
}

/// A readable place name for a controller position.
String placeNameFor(
  String callsign,
  Map<String, AirportRef>? airports,
  List<Sector>? sectors,
) {
  final prefix = callsign.split('_').first.toUpperCase();
  final isArea = callsign.endsWith('_CTR') || callsign.endsWith('_FSS');
  if (isArea && sectors != null) {
    final sector = sectorForCallsign(callsign, sectors);
    // Some sector names carry a frequency suffix, e.g. "Brisbane (Isa) 125.7".
    if (sector != null) {
      return sector.name.replaceAll(RegExp(r'\s+\d{3}\.\d+.*$'), '');
    }
  }
  final airport = airports?[prefix] ?? airports?['K$prefix'];
  if (airport != null) {
    return airport.name.replaceAll(RegExp(r' (International )?Airport$'), '');
  }
  return prefix;
}
