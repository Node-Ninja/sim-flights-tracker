package dev.nodeninja.simflightstracker.api.v2.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;

import java.time.OffsetDateTime;
import java.util.List;

@Data
@Builder
@AllArgsConstructor
public class AtisSummary {
    private String callsign;
    private String atis_code;
    private List<String> text_atis;
    private OffsetDateTime last_updated;
}