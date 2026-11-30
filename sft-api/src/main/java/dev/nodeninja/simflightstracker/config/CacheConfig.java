package dev.nodeninja.simflightstracker.config;

import com.github.benmanes.caffeine.cache.Caffeine;
import org.springframework.cache.CacheManager;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cache.caffeine.CaffeineCacheManager;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
@EnableCaching
public class CacheConfig {
    public static final String AIRLINES = "airlines";
    public static final String AIRPORTS = "airports";
    public static final String AIRPORT_SEARCH = "airportSearch";
    public static final String AIRCRAFT = "aircraft";
    public static final String METAR = "metar";
    public static final String VATSIM_EVENTS = "vatsimEvents";
    public static final String VATSIM_EVENT_DETAILS = "vatsimEventDetails";
    public static final String VATSIM_BOOKINGS = "vatsimBookings";
    public static final String IVAO_EVENTS = "ivaoEvents";
    public static final String IVAO_EVENT_DETAILS = "ivaoEventDetails";

    @Bean
    public CacheManager cacheManager() {
        var manager = new CaffeineCacheManager();

        //  reference data, rarely changes;
        register(manager, AIRLINES, Duration.ofHours(24), 5000);
        register(manager, AIRPORTS, Duration.ofHours(24), 5000);
        register(manager, AIRCRAFT, Duration.ofHours(24), 2000);
        register(manager, AIRPORT_SEARCH, Duration.ofHours(1), 2000);

        //  fetched from the networks on demand;
        register(manager, METAR, Duration.ofMinutes(2), 5000);
        register(manager, VATSIM_EVENTS, Duration.ofMinutes(5), 1);
        register(manager, VATSIM_EVENT_DETAILS, Duration.ofMinutes(5), 500);
        register(manager, VATSIM_BOOKINGS, Duration.ofMinutes(5), 1);
        register(manager, IVAO_EVENTS, Duration.ofMinutes(5), 1);
        register(manager, IVAO_EVENT_DETAILS, Duration.ofMinutes(5), 500);

        return manager;
    }

    private void register(CaffeineCacheManager manager, String name, Duration ttl, long maxEntries) {
        manager.registerCustomCache(name, Caffeine.newBuilder().expireAfterWrite(ttl).maximumSize(maxEntries).build());
    }
}
