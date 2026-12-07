package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.TrackingService;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.RateLimiter;
import com.mockProject.group6.support.ClientInfo;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Page-view tracking (called by every page through common.js) and the admin read-outs. */
@RestController
@RequestMapping("/api")
public class TrackingController {

    private final Auth auth;
    private final TrackingService tracking;
    private final RateLimiter limiter = new RateLimiter();

    public TrackingController(Auth auth, TrackingService tracking) {
        this.auth = auth;
        this.tracking = tracking;
    }

    /** POST /track/page {url, title}: public, guests are tracked too. Always answers 204. */
    @PostMapping("/track/page")
    public ResponseEntity<Object> page(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        if (limiter.allow("page:" + ClientInfo.ip(req), 120, 60_000)) { // a misbehaving client cannot flood the table
            Map<String, Object> b = In.body(body);
            tracking.page(auth.current(req), In.str(b, "url"), In.str(b, "title"), req);
        }
        return Http.none();
    }

    @GetMapping("/admin/tracking/logins")
    public ResponseEntity<Object> logins(HttpServletRequest req) {
        auth.admin(req);
        return Http.ok(tracking.logins());
    }

    @GetMapping("/admin/tracking/pages")
    public ResponseEntity<Object> pages(HttpServletRequest req) {
        auth.admin(req);
        return Http.ok(tracking.pages());
    }
}
