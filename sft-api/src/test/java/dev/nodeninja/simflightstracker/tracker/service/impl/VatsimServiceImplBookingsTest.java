package dev.nodeninja.simflightstracker.tracker.service.impl;

import dev.nodeninja.simflightstracker.api.v2.model.VatsimAtcBooking;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class VatsimServiceImplBookingsTest {
    private static final Instant NOW = Instant.parse("2026-11-10T19:00:00Z");

    private static VatsimAtcBooking booking(String callsign, String start, String end) {
        return VatsimAtcBooking.builder().id(1L).cid(1284743L).type("event").callsign(callsign).start(start).end(end).build();
    }

    @Test
    void writesVatsimsZonelessTimesAsIsoUtc() {
        var result = VatsimServiceImpl.upcomingBookings(
                List.of(booking("EGLL_TWR", "2026-11-10 18:30:00", "2026-11-10 20:30:00")), NOW);

        assertEquals(1, result.size());
        assertEquals("2026-11-10T18:30:00Z", result.get(0).getStart());
        assertEquals("2026-11-10T20:30:00Z", result.get(0).getEnd());
        assertEquals("event", result.get(0).getType());
    }

    @Test
    void dropsEndedFarOffAndUnreadableBookingsAndSortsByStart() {
        var result = VatsimServiceImpl.upcomingBookings(List.of(
                booking("LATE_TWR", "2026-11-11 10:00:00", "2026-11-11 12:00:00"),
                booking("ENDED_TWR", "2026-11-10 09:00:00", "2026-11-10 12:00:00"),
                booking("FAR_TWR", "2029-08-28 10:00:00", "2029-08-28 12:00:00"),
                booking("BAD_TWR", "soon", "2026-11-10 22:00:00"),
                booking("", "2026-11-10 19:00:00", "2026-11-10 22:00:00"),
                booking("EARLY_TWR", "2026-11-10 18:00:00", "2026-11-10 21:00:00")), NOW);

        assertEquals(List.of("EARLY_TWR", "LATE_TWR"), result.stream().map(VatsimAtcBooking::getCallsign).toList());
    }

    @Test
    void emptyWhenVatsimSendsNothing() {
        assertTrue(VatsimServiceImpl.upcomingBookings(null, NOW).isEmpty());
    }
}
