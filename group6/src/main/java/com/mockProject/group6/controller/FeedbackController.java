package com.mockProject.group6.controller;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.FeedbackService;
import com.mockProject.group6.support.ClientInfo;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.RateLimiter;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Feedback form (public, guests may send one) and the admin list of feedback. */
@RestController
@RequestMapping("/api")
public class FeedbackController {

    private final Auth auth;
    private final FeedbackService feedback;
    private final RateLimiter limiter = new RateLimiter();

    public FeedbackController(Auth auth, FeedbackService feedback) {
        this.auth = auth;
        this.feedback = feedback;
    }

    @PostMapping("/feedback")
    public ResponseEntity<Object> submit(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        // the form makes the server send an email to any address, so limit it: 5 per 10 minutes per visitor
        if (!limiter.allow("feedback:" + ClientInfo.ip(req), 5, 10 * 60_000)) throw new ApiException(429, "Too many messages. Please try again in a few minutes.");
        return Http.ok(feedback.submit(auth.current(req), In.body(body)));
    }

    @GetMapping("/admin/feedback")
    public ResponseEntity<Object> list(HttpServletRequest req) {
        auth.admin(req);
        return Http.ok(feedback.list());
    }
}
