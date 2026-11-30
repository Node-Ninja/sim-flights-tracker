package dev.nodeninja.simflightstracker.api.v2.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class FlightPlanSummary {
    private String departure;
    private String arrival;
    /** ICAO aircraft type, e.g. "A35K", so the map can draw a matching icon. */
    private String aircraftShort;
}