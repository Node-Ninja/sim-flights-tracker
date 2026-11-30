package dev.nodeninja.simflightstracker.api.v2.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;
import org.springframework.data.mongodb.core.mapping.Field;

import java.time.Instant;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
@Document(collection = "firebase_device_tokens_stale")
public class FirebaseDeviceTokenStale {
    @Id
    @Field("_id")
    private String id;
    private String token;
    private Instant createdAt;
    private Instant updatedAt;
}
