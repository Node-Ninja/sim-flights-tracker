package dev.nodeninja.simflightstracker.api.v2.controller;

import dev.nodeninja.simflightstracker.api.v2.model.FirebaseDeviceTokenDetails;
import dev.nodeninja.simflightstracker.api.v2.model.UpdateFirebaseDeviceTokenDetails;
import dev.nodeninja.simflightstracker.tracker.service.impl.MessagingService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v2/messaging/token")
public class MessagingController {
    private final MessagingService messagingService;

    @PostMapping("/register")
    public String registerDeviceToken(@RequestBody FirebaseDeviceTokenDetails details) {
        return messagingService.registerDeviceToken(details);
    }

    @PostMapping("/update")
    public String updateDeviceToken(@RequestBody UpdateFirebaseDeviceTokenDetails details) {
        return messagingService.updateDeviceToken(details);
    }
}
