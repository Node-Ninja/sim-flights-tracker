package dev.nodeninja.simflightstracker.tracker.mapper;

import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimFlight;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimFlightPlan;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class TrackerMapperTest {

    private final TrackerMapper mapper = new TrackerMapper();

    @Test
    void vatsimSummaryIncludesAircraftType() {
        var flight = VatsimFlight.builder()
                .callsign("QFA1")
                .flightPlan(VatsimFlightPlan.builder().departure("YSSY").arrival("EGLL").aircraftShort("A35K").build())
                .build();

        var summary = mapper.vatsimFlightToSummary(flight);

        assertEquals("YSSY", summary.getFlightPlan().getDeparture());
        assertEquals("EGLL", summary.getFlightPlan().getArrival());
        assertEquals("A35K", summary.getFlightPlan().getAircraftShort());
    }

    @Test
    void vatsimSummaryWithoutFlightPlanStaysNull() {
        var summary = mapper.vatsimFlightToSummary(VatsimFlight.builder().callsign("N123").build());

        assertNull(summary.getFlightPlan());
    }
}
