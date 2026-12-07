package com.mockProject.group6.service;

import com.mockProject.group6.support.Json;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.net.InetAddress;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Turns an IP address into "City, Region, Country" using the free ip-api.com service (HTTP only, about 45 requests/minute).
 * Results are cached per IP, so a visitor who opens ten pages costs one lookup.
 * When you run the site on your own PC the visitor is 127.0.0.1, which has no location: in that case the
 * lookup uses the public IP of this machine instead, so the demo still shows a real city (marked "local").
 */
@Service
public class GeoService {

    private static final Logger log = LoggerFactory.getLogger(GeoService.class);
    private static final String LOCAL_KEY = "__local__";

    private final Map<String, String> cache = new ConcurrentHashMap<>();
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();

    /** Never throws; returns "Unknown" when the lookup fails. Blocking (up to ~4 s), so call it off the request thread. */
    public String locate(String ip) {
        if (ip == null || ip.isBlank() || !ip.matches("[0-9a-fA-F:.]+")) return "Unknown"; // also blocks hostnames (no DNS lookups)
        boolean local = isPrivate(ip);
        String key = local ? LOCAL_KEY : ip;
        String hit = cache.get(key);
        if (hit != null) return hit;
        String result = lookup(local ? "" : ip);
        if (result == null) return "Unknown"; // not cached, so the next visit tries again
        if (local) result += " (local)";
        cache.put(key, result);
        return result;
    }

    private String lookup(String ip) {
        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create("http://ip-api.com/json/" + ip + "?fields=status,country,regionName,city"))
                    .timeout(Duration.ofSeconds(4)).GET().build();
            HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString());
            if (res.statusCode() != 200) return null;
            Map<String, Object> m = Json.parseMap(res.body());
            if (!"success".equals(m.get("status"))) return null;
            StringBuilder sb = new StringBuilder();
            for (String k : new String[]{"city", "regionName", "country"}) {
                Object v = m.get(k);
                if (v == null || v.toString().isBlank()) continue;
                if (sb.length() > 0 && sb.toString().endsWith(v.toString())) continue; // "Singapore, Singapore"
                if (sb.length() > 0) sb.append(", ");
                sb.append(v);
            }
            return sb.length() == 0 ? null : sb.toString();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return null;
        } catch (Exception e) {
            log.debug("Geo lookup failed for {}: {}", ip, e.toString());
            return null;
        }
    }

    private static boolean isPrivate(String ip) {
        try {
            InetAddress a = InetAddress.getByName(ip); // a literal IP: no DNS involved
            return a.isLoopbackAddress() || a.isSiteLocalAddress() || a.isLinkLocalAddress() || a.isAnyLocalAddress()
                    || ip.toLowerCase().startsWith("fc") || ip.toLowerCase().startsWith("fd");
        } catch (Exception e) {
            return true;
        }
    }
}
