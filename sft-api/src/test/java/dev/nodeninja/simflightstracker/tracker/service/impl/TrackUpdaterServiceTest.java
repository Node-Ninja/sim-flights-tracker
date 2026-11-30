package dev.nodeninja.simflightstracker.tracker.service.impl;

import dev.nodeninja.simflightstracker.api.v2.model.FlightTrack;
import dev.nodeninja.simflightstracker.api.v2.model.LatLng;
import org.junit.jupiter.api.Test;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.data.mongodb.core.query.Query;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyCollection;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class TrackUpdaterServiceTest {
    private static final String COLLECTION = "flight_tracks_vatsim";

    private final MongoTemplate mongo = mock(MongoTemplate.class);
    private final TrackUpdaterService service = new TrackUpdaterService(mongo);

    private static Map<String, LatLng> point(String callsign, long timestamp) {
        return Map.of(callsign, LatLng.builder().latitude(1).longitude(2).altitude(3).speed(4).timestamp(timestamp).build());
    }

    private static FlightTrack saved(long timestamp) {
        return FlightTrack.builder().callsign("ABC").latitude(9).longitude(9).timestamp(timestamp).build();
    }

    @Test
    void flightOnlineAtStartupGetsEarlierPointsFromMongoOnce() {
        when(mongo.find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION)))
                .thenReturn(new ArrayList<>(List.of(saved(200), saved(100), saved(1000))));

        service.updateTracks(point("ABC", 1000), "vatsim");
        service.updateTracks(point("ABC", 2000), "vatsim");

        var first = service.getTrack("ABC", "vatsim").getPoints();
        var second = service.getTrack("ABC", "vatsim").getPoints();

        assertEquals(List.of(100L, 200L, 1000L, 2000L), first.stream().map(FlightTrack::getTimestamp).toList());
        assertEquals(4, second.size());
        assertNull(first.get(0).getCallsign());
        verify(mongo, times(1)).find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION));
    }

    @Test
    void flightFirstSeenLaterNeverReadsMongo() {
        service.updateTracks(point("OLD", 1000), "vatsim");
        service.updateTracks(point("NEW", 2000), "vatsim");

        assertEquals(1, service.getTrack("NEW", "vatsim").getPoints().size());
        verify(mongo, never()).find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION));
    }

    @Test
    void unknownCallsignOnlyReadsMongoBeforeFirstUpdate() {
        when(mongo.find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION))).thenReturn(new ArrayList<>(List.of(saved(100))));

        assertEquals(1, service.getTrack("ABC", "vatsim").getPoints().size());

        service.updateTracks(point("OTHER", 1000), "vatsim");

        assertTrue(service.getTrack("ABC", "vatsim").getPoints().isEmpty());
        verify(mongo, times(1)).find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION));
    }

    @Test
    void mongoFailureOnRestoreStillServesLivePointsAndRetries() {
        when(mongo.find(any(Query.class), eq(FlightTrack.class), eq(COLLECTION)))
                .thenThrow(new RuntimeException("tunnel down"))
                .thenReturn(new ArrayList<>(List.of(saved(100))));

        service.updateTracks(point("ABC", 1000), "vatsim");

        assertEquals(1, service.getTrack("ABC", "vatsim").getPoints().size());
        assertEquals(2, service.getTrack("ABC", "vatsim").getPoints().size());
    }

    @Test
    void mongoFailureOnSaveKeepsPointInMemory() {
        doThrow(new RuntimeException("tunnel down")).when(mongo).insert(anyCollection(), eq(COLLECTION));

        service.updateTracks(point("OTHER", 1000), "vatsim");
        service.updateTracks(point("ABC", 2000), "vatsim");

        assertEquals(1, service.getTrack("ABC", "vatsim").getPoints().size());
    }

    @Test
    void staleRemovalScansOnceThenOnlyTargetsCallsignsThatLeft() {
        service.updateTracks(point("ABC", 1000), "vatsim");
        service.removeStaleTracks(List.of("ABC"), "vatsim");
        service.removeStaleTracks(List.of("ABC"), "vatsim");

        verify(mongo, times(1)).remove(any(Query.class), eq(FlightTrack.class), eq(COLLECTION));

        service.removeStaleTracks(List.of(), "vatsim");

        assertTrue(service.getTrack("ABC", "vatsim").getPoints().isEmpty());

        var captor = org.mockito.ArgumentCaptor.forClass(Query.class);
        verify(mongo, times(2)).remove(captor.capture(), eq(FlightTrack.class), eq(COLLECTION));
        assertTrue(captor.getAllValues().get(0).getQueryObject().toJson().contains("$nin"));
        assertTrue(captor.getAllValues().get(1).getQueryObject().toJson().contains("$in"));
    }

    @Test
    void failedRemovalIsRetried() {
        service.updateTracks(point("ABC", 1000), "vatsim");
        service.removeStaleTracks(List.of("ABC"), "vatsim");

        when(mongo.remove(any(Query.class), eq(FlightTrack.class), eq(COLLECTION)))
                .thenThrow(new RuntimeException("tunnel down"))
                .thenReturn(null);

        service.removeStaleTracks(List.of(), "vatsim");
        service.removeStaleTracks(List.of(), "vatsim");

        verify(mongo, times(3)).remove(any(Query.class), eq(FlightTrack.class), eq(COLLECTION));
    }
}
