package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.AchievementService;
import com.mockProject.group6.support.Http;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Achievement badges (Dec update). Learners only. */
@RestController
@RequestMapping("/api/achievements")
public class AchievementController {

    private final Auth auth;
    private final AchievementService achievements;

    public AchievementController(Auth auth, AchievementService achievements) {
        this.auth = auth;
        this.achievements = achievements;
    }

    /** Every badge with my progress; also unlocks (and notifies about) any badge I have just qualified for. */
    @GetMapping
    public ResponseEntity<Object> mine(HttpServletRequest req) {
        return Http.ok(achievements.list(auth.student(req)));
    }
}
