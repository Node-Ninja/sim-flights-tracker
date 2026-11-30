package dev.nodeninja.simflightstracker.api.v2.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * One position booked on VATSIM ATC Bookings (atc-bookings.vatsim.net).
 * VATSIM sends start and end as UTC without a zone ("2026-11-10 09:00:00");
 * the API returns them as ISO-8601 UTC ("2026-11-10T09:00:00Z").
 * type is booking, event, training or exam.
 */
@Data
@Builder(toBuilder = true)
@AllArgsConstructor
@NoArgsConstructor
public class VatsimAtcBooking {
    private Long id;
    private Long cid;
    private String type;
    private String callsign;
    private String start;
    private String end;
    private String division;
    private String subdivision;
}
