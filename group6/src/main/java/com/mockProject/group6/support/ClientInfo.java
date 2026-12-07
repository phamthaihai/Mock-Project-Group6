package com.mockProject.group6.support;

import jakarta.servlet.http.HttpServletRequest;

/** Who is on the other end of the request: IP address and browser. */
public final class ClientInfo {

    private ClientInfo() {
    }

    /**
     * The caller's IP. Behind a proxy / load balancer the real address is the first entry of X-Forwarded-For.
     * (A client can fake that header, so treat it as a hint for logs, never as proof of identity.)
     */
    public static String ip(HttpServletRequest req) {
        String fwd = req.getHeader("X-Forwarded-For");
        if (fwd != null && !fwd.isBlank()) return In.cut(fwd.split(",")[0].trim(), 64);
        return In.cut(req.getRemoteAddr(), 64);
    }

    public static String userAgent(HttpServletRequest req) {
        String ua = req.getHeader("User-Agent");
        return ua == null ? null : In.cut(ua, 300);
    }
}
