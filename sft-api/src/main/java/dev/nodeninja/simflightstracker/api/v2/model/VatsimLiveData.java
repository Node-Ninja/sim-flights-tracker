package dev.nodeninja.simflightstracker.api.v2.model;

import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimAtis;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class VatsimLiveData {
    private List<FlightSummary> flights;
    private List<AtcSummary> controllers;
    private List<AtisSummary> atis;
}
