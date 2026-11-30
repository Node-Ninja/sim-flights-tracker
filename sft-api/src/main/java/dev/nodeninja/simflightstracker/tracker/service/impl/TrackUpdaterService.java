package dev.nodeninja.simflightstracker.tracker.service.impl;

import dev.nodeninja.simflightstracker.api.v2.model.FlightTrack;
import dev.nodeninja.simflightstracker.api.v2.model.LatLng;
import dev.nodeninja.simflightstracker.api.v2.model.SftFlightTrack;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.data.mongodb.core.query.Criteria;
import org.springframework.data.mongodb.core.query.Query;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Tracks are served from memory. Mongo is only a copy for restarts: a flight that was already
 * online when the API started gets its earlier points from Mongo the first time it is requested.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class TrackUpdaterService {

    private final MongoTemplate mongoTemplate;

    private final Map<String, Map<String, LiveTrack>> tracksByNetwork = new ConcurrentHashMap<>();
    private final Map<String, Set<String>> pendingRemovals = new ConcurrentHashMap<>();
    private final Set<String> startedNetworks = ConcurrentHashMap.newKeySet();
    private final Set<String> cleanedNetworks = ConcurrentHashMap.newKeySet();

    public void updateTracks(Map<String, LatLng> flightData, String network) {
        var tracks = tracksFor(network);
        var isFirstUpdate = !startedNetworks.contains(network);
        List<FlightTrack> tracksToInsert = new ArrayList<>();

        for (Map.Entry<String, LatLng> entry : flightData.entrySet()) {
            String callsign = entry.getKey();
            LatLng point = entry.getValue();

            FlightTrack track = new FlightTrack();
            track.setCallsign(callsign);
            track.setLatitude(point.getLatitude());
            track.setLongitude(point.getLongitude());
            track.setAltitude(point.getAltitude());
            track.setTimestamp(point.getTimestamp());
            track.setSpeed(point.getSpeed());

            tracksToInsert.add(track);

            //  a flight first seen after the first update has no earlier points in Mongo;
            tracks.computeIfAbsent(callsign, key -> new LiveTrack(!isFirstUpdate)).add(FlightTrack.builder()
                    .latitude(point.getLatitude())
                    .longitude(point.getLongitude())
                    .altitude(point.getAltitude())
                    .timestamp(point.getTimestamp())
                    .speed(point.getSpeed())
                    .build());
        }

        startedNetworks.add(network);

        try {
            mongoTemplate.insert(tracksToInsert, "flight_tracks_" + network);
        } catch (Exception e) {
            log.error("Could not save {} tracks :: {}", network, e.getMessage());
        }
    }

    public void removeStaleTracks(List<String> activeCallsigns, String network) {
        Set<String> active = new HashSet<>(activeCallsigns);
        var tracks = tracksFor(network);
        var pending = pendingRemovals.computeIfAbsent(network, key -> ConcurrentHashMap.newKeySet());

        tracks.keySet().removeIf(callsign -> {
            var isStale = !active.contains(callsign);
            if (isStale) { pending.add(callsign); }
            return isStale;
        });

        String collectionName = "flight_tracks_" + network;

        try {
            //  flights that went offline while the API was down are only known to Mongo;
            if (!cleanedNetworks.contains(network)) {
                mongoTemplate.remove(new Query(Criteria.where("callsign").nin(activeCallsigns)), FlightTrack.class, collectionName);
                cleanedNetworks.add(network);
            }

            if (!pending.isEmpty()) {
                var callsigns = new ArrayList<>(pending);
                mongoTemplate.remove(new Query(Criteria.where("callsign").in(callsigns)), FlightTrack.class, collectionName);
                callsigns.forEach(pending::remove);
            }
        } catch (Exception e) {
            log.error("Could not remove stale {} tracks :: {}", network, e.getMessage());
        }
    }

    public SftFlightTrack getTrack(String callsign, String network) {
        var track = tracksFor(network).get(callsign);

        if (track == null) {
            //  before the first update after a restart, Mongo has the only copy;
            List<FlightTrack> points = startedNetworks.contains(network) ? List.of() : loadPoints(callsign, network);

            return SftFlightTrack.builder()
                    .callsign(callsign)
                    .points(points)
                    .build();
        }

        if (!track.hasEarlierPoints()) {
            restoreEarlierPoints(track, callsign, network);
        }

        return SftFlightTrack.builder()
                .callsign(callsign)
                .points(track.points())
                .build();
    }

    private void restoreEarlierPoints(LiveTrack track, String callsign, String network) {
        //  only readers wait here, new points can still be added;
        synchronized (track.restoreLock) {
            if (track.hasEarlierPoints()) { return; }

            try {
                track.restore(loadPoints(callsign, network));
            } catch (Exception e) {
                log.error("Could not restore track {} :: {}", callsign, e.getMessage());
            }
        }
    }

    private List<FlightTrack> loadPoints(String callsign, String network) {
        Query query = new Query(Criteria.where("callsign").is(callsign));

        var points = mongoTemplate.find(query, FlightTrack.class, "flight_tracks_" + network);

        points.forEach(point -> {
            point.setId(null);
            point.setCallsign(null);
        });

        return points;
    }

    private Map<String, LiveTrack> tracksFor(String network) {
        return tracksByNetwork.computeIfAbsent(network, key -> new ConcurrentHashMap<>());
    }

    private static class LiveTrack {
        private final Object restoreLock = new Object();
        private final List<FlightTrack> points = new ArrayList<>();
        private volatile boolean earlierPoints;

        LiveTrack(boolean earlierPoints) {
            this.earlierPoints = earlierPoints;
        }

        boolean hasEarlierPoints() {
            return earlierPoints;
        }

        synchronized void add(FlightTrack point) {
            points.add(point);
        }

        synchronized List<FlightTrack> points() {
            return new ArrayList<>(points);
        }

        synchronized void restore(List<FlightTrack> saved) {
            long firstLive = points.isEmpty() ? Long.MAX_VALUE : points.get(0).getTimestamp();

            var earlier = saved.stream()
                    .filter(point -> point.getTimestamp() < firstLive)
                    .sorted(Comparator.comparingLong(FlightTrack::getTimestamp))
                    .toList();

            points.addAll(0, earlier);
            earlierPoints = true;
        }
    }
}
