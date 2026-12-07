package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.SkillService;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** Skill assessments, badges and the learning roadmap (Group 6 feature). Logged-in users only. */
@RestController
@RequestMapping("/api/skills")
public class SkillController {

    private final Auth auth;
    private final SkillService skills;

    public SkillController(Auth auth, SkillService skills) {
        this.auth = auth;
        this.skills = skills;
    }

    /** Every skill with my badge, my assessment result, my roadmap stages and my progress. */
    @GetMapping("/roadmap")
    public ResponseEntity<Object> roadmap(HttpServletRequest req) {
        return Http.ok(skills.roadmap(auth.require(req)));
    }

    /** The assessment questions for one skill (without the answers). */
    @GetMapping("/{id}/quiz")
    public ResponseEntity<Object> quiz(HttpServletRequest req, @PathVariable("id") int id) {
        return Http.ok(skills.quiz(auth.require(req), id));
    }

    /** Submit {answers:{questionId: optionId}}; returns the score, the badge and what to do next. */
    @PostMapping("/{id}/attempts")
    public ResponseEntity<Object> attempt(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        return Http.ok(skills.attempt(auth.require(req), id, In.body(body)));
    }
}
