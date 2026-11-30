package dev.nodeninja.simflightstracker.tracker.repository;

import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceTokenStale;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FirebaseStaleDeviceTokenRepository extends MongoRepository<FirebaseDeviceTokenStale, String> {
}
