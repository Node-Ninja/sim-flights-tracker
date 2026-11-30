package dev.nodeninja.simflightstracker.config;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class AccessLogConfigTest {
    private static final String REST = " - - [01/Nov/2026:18:51:11 +0000] \"POST /api/v2/vatsim/live-data HTTP/1.1\" 200 103 \"-\" \"Dart\" \"1.1.1.1, 2.2.2.2\" 12ms";

    @Test
    void usesCloudflareClientIpWhenPresent() {
        assertEquals("1.1.1.1" + REST, AccessLogConfig.format("1.1.1.1|10.0.0.5" + REST));
    }

    @Test
    void fallsBackToConnectionAddress() {
        assertEquals("10.0.0.5" + REST, AccessLogConfig.format("-|10.0.0.5" + REST));
    }

    @Test
    void masksAuthIdInPath() {
        assertEquals("a - - \"POST /api/v2/vatsim/user/details/*** HTTP/1.1\"",
                AccessLogConfig.format("a|b - - \"POST /api/v2/vatsim/user/details/01ABC HTTP/1.1\""));
        assertEquals("a - - \"POST /api/v2/vatsim/user/logout/*** HTTP/1.1\"",
                AccessLogConfig.format("a|b - - \"POST /api/v2/vatsim/user/logout/01ABC HTTP/1.1\""));
    }

    @Test
    void masksOauthCodeAndStateButKeepsOtherParams() {
        assertEquals("a - - \"GET /oauth/callback?code=***&state=*** HTTP/1.1\"",
                AccessLogConfig.format("a|b - - \"GET /oauth/callback?code=c1&state=s1 HTTP/1.1\""));
        assertEquals("a - - \"GET /oauth/complete?state=***&status=success HTTP/1.1\"",
                AccessLogConfig.format("a|b - - \"GET /oauth/complete?state=s1&status=success HTTP/1.1\""));
    }

    @Test
    void leavesOtherPathsAlone() {
        assertEquals("a - - \"POST /api/v2/vatsim/flights/UAE83M HTTP/1.1\"",
                AccessLogConfig.format("a|b - - \"POST /api/v2/vatsim/flights/UAE83M HTTP/1.1\""));
    }
}
