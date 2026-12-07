package com.mockProject.group6.security;

import com.mockProject.group6.support.Json;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;

/** HS256 JSON Web Tokens without an extra library. */
@Component
public class JwtService {

    private static final Base64.Encoder ENC = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder DEC = Base64.getUrlDecoder();

    private static final Logger LOG = LoggerFactory.getLogger(JwtService.class);
    private static final int MIN_SECRET_LENGTH = 32;

    /** What a valid token carries: the user id and a fingerprint of the password hash it was issued for. */
    public record Claims(int userId, String pv, int tv) {
    }

    private final byte[] key;
    private final long ttlSeconds;

    /**
     * The signing secret comes from SKILLTRAIL_JWT_SECRET (at least 32 characters).
     * There is no built-in default: when it is not set, a random secret is generated for this run
     * (everyone has to log in again after a restart). A secret that is set but too short stops the app.
     */
    public JwtService(@Value("${skilltrail.jwt.secret:}") String secret,
                      @Value("${skilltrail.jwt.days:7}") long days) {
        if (secret == null || secret.isBlank()) {
            byte[] random = new byte[48];
            new SecureRandom().nextBytes(random);
            secret = Base64.getEncoder().encodeToString(random);
            LOG.warn("SKILLTRAIL_JWT_SECRET is not set: using a random secret for this run, so logins end when the app restarts. Set it in your environment (see README).");
        } else if (secret.length() < MIN_SECRET_LENGTH) {
            throw new IllegalStateException("SKILLTRAIL_JWT_SECRET must be at least " + MIN_SECRET_LENGTH + " characters long");
        }
        this.key = secret.getBytes(StandardCharsets.UTF_8);
        this.ttlSeconds = days * 86400L;
    }

    /** Short fingerprint of a password hash. It is stored in the token, so changing the password ends every older session. */
    public static String fingerprint(String passwordHash) {
        try {
            byte[] d = MessageDigest.getInstance("SHA-256").digest(String.valueOf(passwordHash).getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < 8; i++) sb.append(String.format("%02x", d[i]));
            return sb.toString();
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }

    /** tokenVersion goes up on every logout, which ends all tokens issued before it. */
    public String create(int userId, String role, String passwordHash, int tokenVersion) {
        long now = System.currentTimeMillis() / 1000;
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("sub", String.valueOf(userId));
        payload.put("role", role);
        payload.put("pv", fingerprint(passwordHash));
        payload.put("tv", tokenVersion);
        payload.put("iat", now);
        payload.put("exp", now + ttlSeconds);
        String head = ENC.encodeToString("{\"alg\":\"HS256\",\"typ\":\"JWT\"}".getBytes(StandardCharsets.UTF_8));
        String body = ENC.encodeToString(Json.write(payload).getBytes(StandardCharsets.UTF_8));
        return head + "." + body + "." + sign(head + "." + body);
    }

    /** Returns the claims when the token is valid and not expired, otherwise null. */
    public Claims verify(String token) {
        try {
            String[] p = token.split("\\.");
            if (p.length != 3) return null;
            byte[] expected = sign(p[0] + "." + p[1]).getBytes(StandardCharsets.UTF_8);
            if (!MessageDigest.isEqual(expected, p[2].getBytes(StandardCharsets.UTF_8))) return null;
            Map<String, Object> payload = Json.parseMap(new String(DEC.decode(p[1]), StandardCharsets.UTF_8));
            Object exp = payload.get("exp");
            if (!(exp instanceof Number) || ((Number) exp).longValue() < System.currentTimeMillis() / 1000) return null;
            Object pv = payload.get("pv");
            if (pv == null) return null; // tokens from before password fingerprints must log in again
            Object tv = payload.get("tv");
            return new Claims(Integer.parseInt(String.valueOf(payload.get("sub"))), String.valueOf(pv), tv instanceof Number ? ((Number) tv).intValue() : 0);
        } catch (RuntimeException e) {
            return null;
        }
    }

    private String sign(String data) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key, "HmacSHA256"));
            return ENC.encodeToString(mac.doFinal(data.getBytes(StandardCharsets.UTF_8)));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }
}
