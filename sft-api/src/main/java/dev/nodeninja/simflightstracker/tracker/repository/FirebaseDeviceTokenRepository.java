package dev.nodeninja.simflightstracker.tracker.repository;

import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceToken;

import java.util.Optional;

import org.bson.types.ObjectId;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FirebaseDeviceTokenRepository extends MongoRepository<FirebaseDeviceToken, ObjectId> {
    Optional<FirebaseDeviceToken> findByTokenId(String tokenId);
}
