import 'json.dart';
import 'live.dart';

/// What a VATSIM ATC booking is for. Plain bookings carry no tag.
enum BookingKind { booking, event, training, exam }

/// One position booked on VATSIM ATC Bookings, as the backend caches it.
class AtcBooking {
  final int id;
  final String callsign;
  final BookingKind kind;
  final DateTime start;
  final DateTime end;

  /// The controller's VATSIM CID.
  final String cid;
  final String division;

  const AtcBooking({
    required this.id,
    required this.callsign,
    required this.kind,
    required this.start,
    required this.end,
    this.cid = '',
    this.division = '',
  });

  Facility get facility => Facility.fromCallsign(callsign);

  /// First callsign segment, usually an airport or FIR identifier.
  String get prefix => callsign.split('_').first.toUpperCase();

  bool isActiveAt(DateTime now) => !start.isAfter(now) && end.isAfter(now);

  /// Null when the booking has no usable times.
  static AtcBooking? fromJson(Json json) {
    final start = _utc(json['start']);
    final end = _utc(json['end']);
    final callsign = str(json['callsign']).toUpperCase();
    if (start == null || end == null || callsign.isEmpty) return null;
    return AtcBooking(
      id: integer(json['id']),
      callsign: callsign,
      kind:
          BookingKind.values.asNameMap()[str(json['type']).toLowerCase()] ??
          BookingKind.booking,
      start: start,
      end: end,
      cid: str(json['cid']),
      division: str(json['division']),
    );
  }

  /// The feed's times are UTC; the raw feed writes them without a zone
  /// ("2026-11-10 09:00:00"), so a missing zone is read as UTC.
  static DateTime? _utc(Object? value) {
    if (value is! String || value.isEmpty) return null;
    var s = value.trim().replaceFirst(' ', 'T');
    if (!RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(s)) s = '${s}Z';
    return DateTime.tryParse(s)?.toUtc();
  }
}
