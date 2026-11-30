package dev.nodeninja.simflightstracker.api.v2.controller;

import dev.nodeninja.simflightstracker.tracker.component.LiveDataResponseCache;
import dev.nodeninja.simflightstracker.tracker.component.VatsimLiveDataCache;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestHeader;
import java.util.Objects;
import dev.nodeninja.simflightstracker.api.v2.model.*;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.FlightPlanHistoryItem;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimFlightsHistory;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimUserHours;
import dev.nodeninja.simflightstracker.tracker.service.impl.TrackUpdaterService;
import dev.nodeninja.simflightstracker.tracker.service.VatsimService;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v2/vatsim")
public class VatsimController {
    private static final Object NOT_LOADED = new Object();

    private final VatsimService vatsimService;
    private final TrackUpdaterService trackUpdaterService;
    private final VatsimLiveDataCache vatsimLiveDataCache;
    private final LiveDataResponseCache liveDataResponseCache;

    @PostMapping("/live-data")
    public ResponseEntity<byte[]> getLiveDataResponse(@RequestHeader(value = HttpHeaders.ACCEPT_ENCODING, required = false) String acceptEncoding) {
        return liveDataResponseCache.respond(
                "vatsim-live-data",
                List.of(Objects.requireNonNullElse(vatsimLiveDataCache.getVatsimLiveData(), NOT_LOADED)),
                vatsimService::vatsimLiveData,
                acceptEncoding);
    }

    @PostMapping("/flights/{callSign}")
    public Flight getLiveData(@NotNull @PathVariable String callSign) {
        return vatsimService.flightDetails(callSign);
    }

    @PostMapping("/members/{vatsimId}/flight")
    public Flight getMemberFlight(@NotNull @PathVariable String vatsimId) {
        return vatsimService.memberFlight(vatsimId);
    }

    @PostMapping("/atc/{callSign}")
    public AirTrafficController getAtcDetails(@NotNull @PathVariable String callSign) {
        return vatsimService.atcDetails(callSign);
    }

    @PostMapping("/metar/{icaoId}")
    public String getMetar(@NotNull @PathVariable String icaoId) {
        return vatsimService.metarByAirportIcaoId(icaoId);
    }

    @PostMapping("/events")
    public List<EventSummary> getEvents() {
        return vatsimService.events();
    }

    @PostMapping("/events/{eventId}")
    public VatsimEvent getEventDetails(@NotNull @PathVariable String eventId) {
        return vatsimService.eventDetails(eventId);
    }

    @PostMapping("/bookings")
    public List<VatsimAtcBooking> getAtcBookings() {
        return vatsimService.atcBookings();
    }

    @PostMapping("/transceivers")
    public ResponseEntity<byte[]> getTransceivers(@RequestHeader(value = HttpHeaders.ACCEPT_ENCODING, required = false) String acceptEncoding) {
        return liveDataResponseCache.respond(
                "vatsim-transceivers",
                List.of(Objects.requireNonNullElse(vatsimLiveDataCache.getVatsimTransceivers(), NOT_LOADED)),
                vatsimService::transceivers,
                acceptEncoding);
    }

    @PostMapping("/history/flights/{vatsimId}/{offset}")
    public VatsimFlightsHistory getFlightsHistory(@NotNull @PathVariable String vatsimId, @NotNull @PathVariable int offset) {
        return vatsimService.flightsHistory(vatsimId, offset);
    }

    @PostMapping("/history/plans/{vatsimId}")
    public List<FlightPlanHistoryItem> getFlightsHistory(@NotNull @PathVariable String vatsimId) {
        return vatsimService.flightPlanHistory(vatsimId);
    }

    @PostMapping("/flights/{callSign}/track")
    public SftFlightTrack getFlightTrack(@NotNull @PathVariable String callSign) {
        return trackUpdaterService.getTrack(callSign, "vatsim");
    }

    @PostMapping("/history/hours/{vatsimId}")
    public VatsimUserHours getUserHours(@NotNull @PathVariable String vatsimId) {
        return vatsimService.getUserHours(vatsimId);
    }

    @PostMapping("/auth/start")
    public String startAuth() {
        return vatsimService.startAuth("vatsim");
    }

    @PostMapping("/user/details/{authId}")
    public AuthedUserDetails getUserDetails(@PathVariable String authId) {
        return vatsimService.getAuthedUserDetails(authId);
    }

    @PostMapping("/user/logout/{authId}")
    public String logoutAuth(@NotNull @PathVariable String authId) {
        vatsimService.destroyVatsimRecord(authId);

        return "OK";
    }

    @PostMapping("/history/atc/{vatsimId}")
    public VatsimATCHistory getATCHistory(@NotNull @PathVariable String vatsimId) {
        return vatsimService.atcHistory(vatsimId);
    }
}
