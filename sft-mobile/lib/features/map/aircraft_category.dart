import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/theme/app_colors.dart';

/// Silhouette groups for map icons, chosen from the ICAO type designator.
enum AircraftCategory {
  heavyQuad,
  wideTwin,
  narrowBody,
  regionalJet,
  turboprop,
  businessJet,
  piston,
  helicopter,
  military;

  /// The category for an ICAO type such as "A35K", or null when unknown
  /// (the map then uses the generic plane icon).
  static AircraftCategory? fromType(String? raw) {
    final type = normalizeType(raw);
    if (type == null) return null;
    for (final entry in _types.entries) {
      if (entry.value.contains(type)) return entry.key;
    }
    // Families not listed one by one.
    if (RegExp(r'^B73[0-9M]$|^B3[89X]M$|^A3[12][0-9N]$|^A2[01]N$|^MD8[0-9]$')
        .hasMatch(type)) {
      return narrowBody;
    }
    if (RegExp(r'^B74|^A34').hasMatch(type)) return heavyQuad;
    if (RegExp(r'^B7[678]|^A33|^A35').hasMatch(type)) return wideTwin;
    if (RegExp(r'^CRJ|^E1[3-9]|^E2[0-9]|^BCS').hasMatch(type)) {
      return regionalJet;
    }
    return null;
  }
}

/// Pulls the ICAO designator out of values like "B738", "B738/L" or
/// "H/B744/L".
String? normalizeType(String? raw) {
  if (raw == null) return null;
  for (final part in raw.toUpperCase().trim().split('/')) {
    if (RegExp(r'^[A-Z0-9]{2,4}$').hasMatch(part) &&
        !RegExp(r'^[A-Z]$').hasMatch(part)) {
      return part;
    }
  }
  return null;
}

const _types = <AircraftCategory, Set<String>>{
  AircraftCategory.heavyQuad: {
    'A388',
    'A380',
    'B741',
    'B742',
    'B743',
    'B744',
    'B748',
    'B74S',
    'B74R',
    'A342',
    'A343',
    'A345',
    'A346', //
    'IL96', 'A124', 'A225', 'C5', 'C5M', 'B52', 'K35R', 'C17', 'E3TF', 'E3CF',
  },
  AircraftCategory.wideTwin: {
    'A306',
    'A30B',
    'A310',
    'A332',
    'A333',
    'A337',
    'A338',
    'A339',
    'A359',
    'A35K',
    'B762',
    'B763',
    'B764', //
    'B772',
    'B77L',
    'B773',
    'B77W',
    'B778',
    'B779',
    'B788',
    'B789',
    'B78X',
    'MD11',
    'DC10',
    'L101',
    'IL86',
    'KC2',
    'A3ST',
  },
  AircraftCategory.narrowBody: {
    'A318',
    'A319',
    'A320',
    'A321',
    'A19N',
    'A20N',
    'A21N',
    'B712',
    'B721',
    'B722',
    'B752',
    'B753',
    'B737', //
    'B738',
    'B739',
    'B38M',
    'B39M',
    'B37M',
    'B3XM',
    'MD90',
    'DC93',
    'DC95',
    'T154',
    'C919',
    'B461',
    'B462',
    'B463',
  },
  AircraftCategory.regionalJet: {
    'CRJ1',
    'CRJ2',
    'CRJ7',
    'CRJ9',
    'CRJX',
    'E135',
    'E145',
    'E170',
    'E175',
    'E75L',
    'E75S',
    'E190',
    'E195', //
    'E290',
    'E295',
    'BCS1',
    'BCS3',
    'F100',
    'F70',
    'RJ70',
    'RJ85',
    'RJ1H',
    'SU95',
    'AJ27',
    'J328',
  },
  AircraftCategory.turboprop: {
    'AT43',
    'AT45',
    'AT46',
    'AT72',
    'AT73',
    'AT75',
    'AT76',
    'DH8A',
    'DH8B',
    'DH8C',
    'DH8D',
    'SF34',
    'SB20', //
    'JS31',
    'JS32',
    'JS41',
    'D328',
    'F50',
    'F27',
    'B190',
    'BE20',
    'BE30',
    'BE9L',
    'BE99',
    'PC12',
    'C208',
    'DHC6', //
    'TBM7',
    'TBM8',
    'TBM9',
    'C130',
    'C30J',
    'A400',
    'L410',
    'ATP',
    'AN24',
    'AN26',
    'P180',
    'PAY3',
    'C295',
    'CN35',
  },
  AircraftCategory.businessJet: {
    'C25A',
    'C25B',
    'C25C',
    'C25M',
    'C510',
    'C525',
    'C550',
    'C560',
    'C56X',
    'C650',
    'C680',
    'C68A',
    'C700', //
    'C750',
    'LJ35',
    'LJ45',
    'LJ60',
    'LJ75',
    'GLF4',
    'GLF5',
    'GLF6',
    'GLEX',
    'GL5T',
    'GL7T',
    'G280',
    'CL30',
    'CL35', //
    'CL60',
    'FA7X',
    'FA8X',
    'F2TH',
    'F900',
    'FA50',
    'E55P',
    'E50P',
    'E545',
    'E550',
    'PC24',
    'H25B',
    'HDJT',
    'SF50', //
    'BE40', 'PRM1', 'GALX', 'ASTR', 'LJ40', 'LJ70',
  },
  AircraftCategory.piston: {
    'C150',
    'C152',
    'C162',
    'C170',
    'C172',
    'C177',
    'C180',
    'C182',
    'C185',
    'C206',
    'C210',
    'C310',
    'C340', //
    'C414',
    'C421',
    'P28A',
    'P28B',
    'P28R',
    'P28T',
    'P32R',
    'PA24',
    'PA28',
    'PA30',
    'PA31',
    'PA32',
    'PA34',
    'PA44', //
    'PA46',
    'PA18',
    'J3',
    'SR20',
    'SR22',
    'S22T',
    'DA40',
    'DA42',
    'DA62',
    'DA20',
    'BE33',
    'BE35',
    'BE36',
    'BE55', //
    'BE58',
    'BE76',
    'M20P',
    'M20T',
    'DR40',
    'C42',
    'RV7',
    'RV8',
    'RV10',
    'TB20',
    'TB21',
    'AA5',
    'DV20',
    'GLAS',
  },
  AircraftCategory.helicopter: {
    'EC20',
    'EC30',
    'EC35',
    'EC45',
    'EC55',
    'EC75',
    'EC25',
    'H160',
    'H125',
    'H130',
    'H135',
    'H145',
    'H175', //
    'AS50',
    'AS55',
    'AS65',
    'AS32',
    'B06',
    'B06T',
    'B407',
    'B412',
    'B429',
    'B505',
    'R22',
    'R44',
    'R66',
    'S76', //
    'S92',
    'A109',
    'A119',
    'A139',
    'A169',
    'A189',
    'H500',
    'H60',
    'UH60',
    'MI8',
    'CH47',
    'H47',
    'NH90',
    'EH10',
  },
  AircraftCategory.military: {
    'F16',
    'F18',
    'F18S',
    'F18H',
    'F35',
    'F22',
    'F15',
    'F15C',
    'F15E',
    'EUFI',
    'RFAL',
    'JAS3',
    'TOR',
    'MIR2', //
    'SU27',
    'SU30',
    'SU35',
    'SU57',
    'MG29',
    'MG31',
    'F14',
    'A10',
    'F4',
    'HAWK',
    'T38',
    'T45',
    'F117',
    'B1',
    'B2',
  },
};

/// Top-down silhouette for a category in a 100×100 box, nose up.
Path silhouette(AircraftCategory category) => switch (category) {
  AircraftCategory.heavyQuad => _jet(
    span: 96,
    body: 11,
    wingY: 34,
    sweep: 22,
    rootChord: 24,
    tipChord: 6,
    tail: 38,
    engines: [17, 32],
  ),
  AircraftCategory.wideTwin => _jet(
    span: 92,
    body: 10,
    wingY: 35,
    sweep: 20,
    rootChord: 22,
    tipChord: 6,
    tail: 36,
    engines: [19],
  ),
  AircraftCategory.narrowBody => _jet(
    span: 80,
    body: 8,
    wingY: 38,
    sweep: 16,
    rootChord: 18,
    tipChord: 5,
    tail: 30,
    engines: [14],
    top: 10,
    bottom: 90,
  ),
  AircraftCategory.regionalJet => _jet(
    span: 70,
    body: 7,
    wingY: 40,
    sweep: 11,
    rootChord: 15,
    tipChord: 5,
    tail: 28,
    rearEngines: true,
    top: 14,
    bottom: 88,
  ),
  AircraftCategory.businessJet => _jet(
    span: 58,
    body: 7,
    wingY: 44,
    sweep: 13,
    rootChord: 14,
    tipChord: 4,
    tail: 24,
    rearEngines: true,
    top: 20,
    bottom: 84,
  ),
  AircraftCategory.turboprop => _jet(
    span: 86,
    body: 7,
    wingY: 38,
    sweep: 0,
    rootChord: 11,
    tipChord: 7,
    tail: 28,
    engines: [16],
    props: true,
    top: 14,
    bottom: 88,
  ),
  AircraftCategory.piston => _jet(
    span: 72,
    body: 7,
    wingY: 38,
    sweep: 0,
    rootChord: 12,
    tipChord: 10,
    tail: 26,
    props: true,
    nosedProp: true,
    top: 22,
    bottom: 82,
  ),
  AircraftCategory.helicopter => _helicopter(),
  AircraftCategory.military => _fighter(),
};

Path _jet({
  required double span,
  required double body,
  required double wingY,
  required double sweep,
  required double rootChord,
  required double tipChord,
  required double tail,
  List<double> engines = const [],
  bool rearEngines = false,
  bool props = false,
  bool nosedProp = false,
  double top = 6,
  double bottom = 94,
}) {
  const c = 50.0;
  final half = body / 2;
  final path = _Pieces()
    // Fuselage with a rounded nose and tapered tail.
    ..addRRect(
      RRect.fromLTRBAndCorners(
        c - half,
        top,
        c + half,
        bottom,
        topLeft: Radius.circular(half),
        topRight: Radius.circular(half),
        bottomLeft: Radius.circular(half / 2),
        bottomRight: Radius.circular(half / 2),
      ),
    );

  for (final side in [-1.0, 1.0]) {
    // Main wing.
    path.addPolygon([
      Offset(c + side * half, wingY),
      Offset(c + side * span / 2, wingY + sweep),
      Offset(c + side * span / 2, wingY + sweep + tipChord),
      Offset(c + side * half, wingY + rootChord),
    ], true);
    // Tailplane.
    final tailY = bottom - 14;
    path.addPolygon([
      Offset(c + side * half, tailY),
      Offset(c + side * tail / 2, tailY + sweep * 0.35 + 2),
      Offset(c + side * tail / 2, tailY + sweep * 0.35 + 6),
      Offset(c + side * half, tailY + 10),
    ], true);
    // Engines under the wing, or pods on the rear fuselage.
    for (final x in engines) {
      final along = x / (span / 2);
      // Nacelles sit ahead of the leading edge so they read at small sizes.
      final y = wingY + sweep * along - (props ? 5 : 7);
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c + side * x, y + 4),
            width: props ? 5 : 7,
            height: props ? 13 : 14,
          ),
          const Radius.circular(3),
        ),
      );
      if (props) {
        path.addRect(
          Rect.fromCenter(
            center: Offset(c + side * x, y - 2.5),
            width: 14,
            height: 1.6,
          ),
        );
      }
    }
    if (rearEngines) {
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c + side * (half + 3), bottom - 26),
            width: 5,
            height: 13,
          ),
          const Radius.circular(2.5),
        ),
      );
    }
  }
  if (nosedProp) {
    path.addRect(
      Rect.fromCenter(center: Offset(c, top - 1.5), width: 18, height: 1.8),
    );
  }
  return path.union();
}

Path _helicopter() {
  const c = 50.0;
  return (_Pieces()
        ..addOval(
          Rect.fromCenter(center: const Offset(c, 38), width: 20, height: 30),
        )
        ..addRect(
          Rect.fromCenter(center: const Offset(c, 66), width: 4, height: 36),
        )
        ..addRect(
          Rect.fromCenter(center: const Offset(c, 84), width: 16, height: 3),
        )
        // Rotor blades.
        ..addPolygon(const [
          Offset(14, 34),
          Offset(86, 40),
          Offset(86, 43),
          Offset(14, 37),
        ], true)
        ..addPolygon(const [
          Offset(47, 4),
          Offset(53, 4),
          Offset(53, 72),
          Offset(47, 72),
        ], true))
      .union();
}

Path _fighter() {
  const c = 50.0;
  return (_Pieces()..addPolygon(const [
        Offset(c, 4),
        Offset(c + 5, 22),
        Offset(c + 32, 70),
        Offset(c + 32, 76),
        Offset(c + 6, 72),
        Offset(c + 14, 92),
        Offset(c - 14, 92),
        Offset(c - 6, 72),
        Offset(c - 32, 76),
        Offset(c - 32, 70),
        Offset(c - 5, 22),
      ], true))
      .union();
}

/// Collects shapes and merges them into one outline, so overlapping parts
/// (wing over fuselage) neither cancel out nor show seams.
class _Pieces {
  final _paths = <Path>[];

  void addRRect(RRect r) => _paths.add(Path()..addRRect(r));
  void addRect(Rect r) => _paths.add(Path()..addRect(r));
  void addOval(Rect r) => _paths.add(Path()..addOval(r));
  void addPolygon(List<Offset> points, bool close) =>
      _paths.add(Path()..addPolygon(points, close));

  Path union() =>
      _paths.reduce((a, b) => Path.combine(PathOperation.union, a, b));
}

/// Pre-renders each category's silhouette once as an image the map
/// painter can stamp cheaply.
Future<Map<AircraftCategory, ui.Image>> renderSilhouettes({
  int pixels = 96,
}) async {
  final images = <AircraftCategory, ui.Image>{};
  final scale = pixels / 100;
  for (final category in AircraftCategory.values) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    final path = silhouette(category);
    // Dark outline for contrast on busy map areas, then the coral fill.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xCC151926),
    );
    canvas.drawPath(path, Paint()..color = AppColors.coral);
    images[category] = await recorder.endRecording().toImage(pixels, pixels);
  }
  return images;
}
