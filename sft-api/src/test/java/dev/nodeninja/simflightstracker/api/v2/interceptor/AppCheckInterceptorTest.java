package dev.nodeninja.simflightstracker.api.v2.interceptor;

import com.auth0.jwt.JWT;
import com.auth0.jwt.algorithms.Algorithm;
import com.sun.net.httpserver.HttpServer;
import dev.nodeninja.simflightstracker.config.ApplicationConfigProperties;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPrivateKey;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.when;

class AppCheckInterceptorTest {
    private final AtomicInteger keyDownloads = new AtomicInteger();
    private HttpServer jwksServer;
    private KeyPair keys;
    private AppCheckInterceptor interceptor;

    private static String base64Url(java.math.BigInteger value) {
        var bytes = value.toByteArray();
        if (bytes[0] == 0) { bytes = java.util.Arrays.copyOfRange(bytes, 1, bytes.length); }
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    @BeforeEach
    void setUp() throws Exception {
        var generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);
        keys = generator.generateKeyPair();

        var publicKey = (RSAPublicKey) keys.getPublic();
        var jwks = String.format(
                "{\"keys\":[{\"kty\":\"RSA\",\"use\":\"sig\",\"alg\":\"RS256\",\"kid\":\"k1\",\"n\":\"%s\",\"e\":\"%s\"}]}",
                base64Url(publicKey.getModulus()), base64Url(publicKey.getPublicExponent()));

        jwksServer = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        jwksServer.createContext("/jwks", exchange -> {
            keyDownloads.incrementAndGet();
            var body = jwks.getBytes(StandardCharsets.UTF_8);
            exchange.sendResponseHeaders(200, body.length);
            exchange.getResponseBody().write(body);
            exchange.close();
        });
        jwksServer.start();

        var props = Mockito.mock(ApplicationConfigProperties.class, Mockito.RETURNS_DEEP_STUBS);
        when(props.getFirebase().getProjectName()).thenReturn("sft");
        when(props.getFirebase().getProjectNumber()).thenReturn("123");
        when(props.getFirebase().getAppCheckJwk()).thenReturn("http://127.0.0.1:" + jwksServer.getAddress().getPort() + "/jwks");

        interceptor = new AppCheckInterceptor(props);
    }

    @AfterEach
    void tearDown() {
        jwksServer.stop(0);
    }

    private String token(KeyPair signer, String... audience) {
        return JWT.create()
                .withKeyId("k1")
                .withAudience(audience)
                .withExpiresAt(Date.from(Instant.now().plusSeconds(600)))
                .sign(Algorithm.RSA256((RSAPublicKey) signer.getPublic(), (RSAPrivateKey) signer.getPrivate()));
    }

    private MockHttpServletResponse call(String token) {
        var request = new MockHttpServletRequest();
        request.addHeader("Authorization", "Bearer " + token);
        var response = new MockHttpServletResponse();
        var allowed = interceptor.preHandle(request, response, new Object());
        assertEquals(allowed, response.getStatus() == 200);
        return response;
    }

    @Test
    void validTokensDownloadTheKeysOnlyOnce() {
        var token = token(keys, "sft", "123");

        for (int i = 0; i < 5; i++) {
            assertEquals(200, call(token).getStatus());
        }

        assertEquals(1, keyDownloads.get());
    }

    @Test
    void wrongAudienceIsRejected() {
        assertEquals(401, call(token(keys, "someone-else", "999")).getStatus());
    }

    @Test
    void tokenFromAnotherSignerIsRejected() throws Exception {
        var generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);

        assertEquals(403, call(token(generator.generateKeyPair(), "sft", "123")).getStatus());
    }

    @Test
    void missingTokenIsRejected() {
        var response = new MockHttpServletResponse();

        assertFalse(interceptor.preHandle(new MockHttpServletRequest(), response, new Object()));
        assertEquals(401, response.getStatus());
        assertTrue(keyDownloads.get() == 0);
    }
}
