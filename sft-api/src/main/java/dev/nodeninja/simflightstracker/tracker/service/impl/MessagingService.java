package dev.nodeninja.simflightstracker.tracker.service.impl;

import com.github.f4b6a3.ulid.UlidCreator;
import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceToken;
import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceTokenDetails;
import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceTokenStale;
import dev.nodeninja.simflightstracker.api.v2.model.UpdateFirebaseDeviceTokenDetails;
import dev.nodeninja.simflightstracker.tracker.repository.FirebaseDeviceTokenRepository;
import dev.nodeninja.simflightstracker.tracker.repository.FirebaseStaleDeviceTokenRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Slf4j
@Service
@RequiredArgsConstructor
public class MessagingService {
    private final FirebaseDeviceTokenRepository deviceTokenRepository;
    private final FirebaseStaleDeviceTokenRepository staleDeviceTokenRepository;

    public String registerDeviceToken(FirebaseDeviceTokenDetails details) {
        try {
            var recordId = UlidCreator.getUlid();
            var now = Instant.now();

            var record = FirebaseDeviceToken.builder()
                    .tokenId(recordId.toString())
                    .token(details.getToken())
                    .platform(details.getPlatform())
                    .device(details.getDevice())
                    .createdAt(now)
                    .updatedAt(now)
                    .build();

            var created = deviceTokenRepository.save(record);

            log.debug("Token saved with id {}", created.getTokenId());

            return created.getTokenId();
        } catch (Exception e) {
            log.error("Could not create token.", e);
            return "";
        }
    }

    public String updateDeviceToken(UpdateFirebaseDeviceTokenDetails details) {
        var now = Instant.now();

        try {
            var record = deviceTokenRepository.findByTokenId(details.getTokenId()).orElse(null);

            if (record == null) {
                log.warn("Could not find token with id {}", details.getTokenId());
                return "";
            }

            record.setToken(details.getNewToken());
            record.setUpdatedAt(now);

            var updated = deviceTokenRepository.save(record);

            // saving old token to unsubscribe it from topics. Need to figure this out later;
            var staleTokenRecord = FirebaseDeviceTokenStale.builder()
                    .id(UlidCreator.getUlid().toString())
                    .token(details.getOldToken())
                    .createdAt(now)
                    .updatedAt(now)
                    .build();

            var stale = staleDeviceTokenRepository.save(staleTokenRecord);

            log.debug("Token updated with id {}", updated.getTokenId());

            return updated.getTokenId();
        } catch (Exception e) {
            log.error("Could not update token with id {}", details.getTokenId(), e);
            return "";
        }
    }
}
