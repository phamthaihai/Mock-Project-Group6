package com.mockProject.group6.controller;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.service.AccountService;
import com.mockProject.group6.service.TrackingService;
import jakarta.servlet.http.HttpServletRequest;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Login, Google sign-in and forgot / reset password. (Register and email verification are in RegisterController.) */
@RestController
@RequestMapping("/api/auth")
public class LoginController {

    private final AccountService accounts;
    private final com.mockProject.group6.security.Auth auth;
    private final TrackingService tracking;

    public LoginController(AccountService accounts, com.mockProject.group6.security.Auth auth, TrackingService tracking) {
        this.accounts = accounts;
        this.auth = auth;
        this.tracking = tracking;
    }

    /** Writes the login history row (date/time, IP, location, device) for a successful sign-in. */
    private void trackSuccess(HttpServletRequest req, Map<String, Object> session, String method) {
        if (session.get("user") instanceof Map<?, ?> u) {
            tracking.login(In.toInt(u.get("userId")), u.get("email") == null ? null : u.get("email").toString(), "SUCCESS", method, req);
        }
    }

    /** Ends the caller's tokens on the server. Always succeeds, even without a valid token. */
    @PostMapping("/logout")
    public ResponseEntity<Object> logout(jakarta.servlet.http.HttpServletRequest req) {
        com.mockProject.group6.security.AuthUser me = auth.current(req);
        if (me != null) accounts.logout(me.userId());
        return Http.none();
    }

    @PostMapping("/login")
    public ResponseEntity<Object> login(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        Map<String, Object> b = In.body(body);
        try {
            Map<String, Object> session = accounts.login(b);
            trackSuccess(req, session, "PASSWORD");
            return Http.ok(session);
        } catch (ApiException e) {
            tracking.login(null, In.trim(b, "email"), e.getStatus() == 401 ? "FAILED" : "BLOCKED", "PASSWORD", req); // wrong password, banned or unverified
            throw e;
        }
    }

    @PostMapping("/google")
    public ResponseEntity<Object> google(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        try {
            Map<String, Object> session = accounts.google(In.body(body));
            trackSuccess(req, session, "GOOGLE");
            return Http.ok(session);
        } catch (ApiException e) {
            tracking.login(null, null, e.getStatus() == 401 ? "FAILED" : "BLOCKED", "GOOGLE", req);
            throw e;
        }
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<Object> forgot(@RequestBody(required = false) Map<String, Object> body) {
        return Http.ok(accounts.forgotPassword(In.body(body)));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<Object> reset(@RequestBody(required = false) Map<String, Object> body) {
        accounts.resetPassword(In.body(body));
        return Http.none();
    }
}
