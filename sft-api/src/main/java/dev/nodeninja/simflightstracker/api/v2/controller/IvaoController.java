package dev.nodeninja.simflightstracker.api.v2.controller;

import dev.nodeninja.simflightstracker.tracker.component.IvaoLiveDataCache;
import dev.nodeninja.simflightstracker.tracker.component.LiveDataResponseCache;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestHeader;
import java.util.Arrays;
import dev.nodeninja.simflightstracker.api.v2.model.*;
import dev.nodeninja.simflightstracker.tracker.service.IvaoService;
import dev.nodeninja.simflightstracker.tracker.service.impl.TrackUpdaterService;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v2/ivao")
public class IvaoController {
    private final IvaoService ivaoService;
    private final TrackUpdaterService trackUpdaterService;
    private final IvaoLiveDataCache ivaoLiveDataCache;
    private final LiveDataResponseCache liveDataResponseCache;

    @PostMapping("/live-data")
    public ResponseEntity<byte[]> getLiveDataResponse(@RequestHeader(value = HttpHeaders.ACCEPT_ENCODING, required = false) String acceptEncoding) {
        return liveDataResponseCache.respond(
                "ivao-live-data",
                Arrays.asList(ivaoLiveDataCache.getIvaoFlights(), ivaoLiveDataCache.getIvaoControllers()),
                ivaoService::liveData,
                acceptEncoding);
    }

    @PostMapping("/flights/{callsign}")
    public Flight getFlightDetails(@PathVariable String callsign) {
        return ivaoService.flightDetails(callsign);
    }

    @PostMapping("/atc/{callsign}")
    public AirTrafficController getAtcDetails(@PathVariable String callsign) {
        return ivaoService.atcDetails(callsign);
    }

    @PostMapping("/flights")
    public List<FlightSummary> getFlights() {
        return ivaoService.getFlights();
    }

        @PostMapping("/events")
    public List<EventSummary> getEvents() {
        return ivaoService.events();
    }

    @PostMapping("/events/{eventId}")
    public EventDetails getEventDetails(@NotNull @PathVariable String eventId) {
        return ivaoService.eventDetails(eventId);
    }

    @PostMapping("/flights/{callSign}/track")
    public SftFlightTrack getFlightTrack(@NotNull @PathVariable String callSign) {
        return trackUpdaterService.getTrack(callSign, "ivao");
    }
}
