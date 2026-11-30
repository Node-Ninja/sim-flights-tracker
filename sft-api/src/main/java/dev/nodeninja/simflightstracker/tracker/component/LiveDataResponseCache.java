package dev.nodeninja.simflightstracker.tracker.component;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.apache.commons.lang3.StringUtils;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Supplier;
import java.util.zip.GZIPOutputStream;

/**
 * Builds a live data response once per refresh instead of once per request. A response is
 * rebuilt when any of its sources is a different object, which is what a refresh produces.
 */
@Component
@RequiredArgsConstructor
public class LiveDataResponseCache {
    private final ObjectMapper objectMapper;
    private final Map<String, CachedResponse> responses = new ConcurrentHashMap<>();

    public ResponseEntity<byte[]> respond(String key, List<?> sources, Supplier<Object> body, String acceptEncoding) {
        var response = responses.get(key);

        if (response == null || !response.isBuiltFrom(sources)) {
            synchronized (this) {
                response = responses.get(key);

                if (response == null || !response.isBuiltFrom(sources)) {
                    response = build(sources, body.get());
                    responses.put(key, response);
                }
            }
        }

        var builder = ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_JSON)
                .header(HttpHeaders.VARY, HttpHeaders.ACCEPT_ENCODING);

        if (StringUtils.containsIgnoreCase(acceptEncoding, "gzip")) {
            return builder.header(HttpHeaders.CONTENT_ENCODING, "gzip").body(response.gzip());
        }

        return builder.body(response.json());
    }

    private CachedResponse build(List<?> sources, Object body) {
        try {
            var json = objectMapper.writeValueAsBytes(body);
            var buffer = new ByteArrayOutputStream(json.length / 4);

            try (var gzip = new GZIPOutputStream(buffer)) {
                gzip.write(json);
            }

            return new CachedResponse(sources, json, buffer.toByteArray());
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("Could not serialize live data", e);
        } catch (IOException e) {
            throw new IllegalStateException("Could not compress live data", e);
        }
    }

    private record CachedResponse(List<?> sources, byte[] json, byte[] gzip) {
        boolean isBuiltFrom(List<?> other) {
            if (sources.size() != other.size()) { return false; }

            for (int i = 0; i < sources.size(); i++) {
                if (sources.get(i) != other.get(i)) { return false; }
            }

            return true;
        }
    }
}
