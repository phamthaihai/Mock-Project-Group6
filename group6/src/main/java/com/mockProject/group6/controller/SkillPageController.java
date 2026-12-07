package com.mockProject.group6.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Pages of the skill feature. They have their own controller so PageController is untouched. Spring picks these exact paths before
 * PageController's "/{page}.html" pattern.
 */
@Controller
public class SkillPageController {

    @GetMapping("/skills.html")
    public String skills() {
        return "skills";
    }

    @GetMapping("/skill-quiz.html")
    public String skillQuiz() {
        return "skill-quiz";
    }
}
