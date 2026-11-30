package dev.nodeninja.simflightstracker.tracker.component;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.zip.GZIPInputStream;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;

class LiveDataResponseCacheTest {
    private final LiveDataResponseCache cache = new LiveDataResponseCache(new ObjectMapper());
    private final AtomicInteger builds = new AtomicInteger();

    private Object body() {
        return Map.of("build", builds.incrementAndGet());
    }

    @Test
    void buildsOncePerSource() {
        var source = new Object();

        cache.respond("key", List.of(source), this::body, "gzip");
        cache.respond("key", List.of(source), this::body, null);
        assertEquals(1, builds.get());

        cache.respond("key", List.of(new Object()), this::body, null);
        assertEquals(2, builds.get());
    }

    @Test
    void gzipOnlyWhenAsked() throws IOException {
        var source = new Object();

        var plain = cache.respond("key", List.of(source), this::body, null);
        var zipped = cache.respond("key", List.of(source), this::body, "br, GZIP");

        assertNull(plain.getHeaders().getFirst("Content-Encoding"));
        assertEquals("gzip", zipped.getHeaders().getFirst("Content-Encoding"));
        assertEquals("Accept-Encoding", zipped.getHeaders().getFirst("Vary"));

        try (var unzipped = new GZIPInputStream(new ByteArrayInputStream(zipped.getBody()))) {
            assertArrayEquals(plain.getBody(), unzipped.readAllBytes());
        }
    }

    @Test
    void failuresAreNotCachedAndNullSourcesWork() {
        List<Object> notLoaded = Arrays.asList(null, null);

        assertThrows(IllegalArgumentException.class, () -> cache.respond("key", notLoaded, () -> {
            throw new IllegalArgumentException("not loaded");
        }, null));

        cache.respond("key", notLoaded, this::body, null);
        assertEquals(1, builds.get());
    }
}
