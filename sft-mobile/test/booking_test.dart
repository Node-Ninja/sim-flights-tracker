import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/booking.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/control/booked_atc.dart';

void main() {
  test('reads the feed\'s zoneless times as UTC', () {
    final b = AtcBooking.fromJson({
      'id': 153166,
      'cid': 1284743,
      'type': 'training',
      'callsign': 'egll_n_twr',
      'start': '2026-11-10 09:00:00',
      'end': '2026-11-10T21:00:00Z',
    })!;
    expect(b.callsign, 'EGLL_N_TWR');
    expect(b.kind, BookingKind.training);
    expect(b.facility, Facility.tower);
    expect(b.prefix, 'EGLL');
    expect(b.start, DateTime.utc(2026, 11, 10, 9));
    expect(b.end, DateTime.utc(2026, 11, 10, 21));
    expect(b.cid, '1284743');
  });

  test('skips bookings without times and tags unknown types plainly', () {
    expect(AtcBooking.fromJson({'callsign': 'EGLL_TWR'}), isNull);
    final b = AtcBooking.fromJson({
      'callsign': 'EGLL_TWR',
      'type': 'mentoring',
      'start': '2026-11-10 09:00:00',
      'end': '2026-11-10 10:00:00',
    })!;
    expect(b.kind, BookingKind.booking);
  });

  test('today leaves out ended bookings; later days are whole Zulu days', () {
    AtcBooking at(String cs, int startH, int endH, [int day = 10]) =>
        AtcBooking(
          id: 0,
          callsign: cs,
          kind: BookingKind.booking,
          start: DateTime.utc(2026, 11, day, startH),
          end: DateTime.utc(2026, 11, day, endH),
        );
    final all = [
      at('A_TWR', 9, 12),
      at('B_TWR', 18, 22),
      at('C_TWR', 21, 23),
      at('D_TWR', 8, 10, 11),
    ];
    final now = DateTime.utc(2026, 11, 10, 19);
    expect(bookingsOnDay(all, now, false, 0).map((b) => b.callsign), [
      'B_TWR',
      'C_TWR',
    ]);
    expect(bookingsOnDay(all, now, false, 1).map((b) => b.callsign), [
      'D_TWR',
    ]);
  });
}
