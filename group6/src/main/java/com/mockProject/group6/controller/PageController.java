package com.mockProject.group6.controller;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.server.ResponseStatusException;

import java.util.Set;

/**
 * Serves the pages in src/main/resources/templates. A file in templates/ is not public by itself,
 * so each page URL (for example /profile.html) is mapped here to the view with the same name.
 * When you add a page, put it in templates/ and add its name to PAGES.
 */
@Controller
public class PageController {

    private static final Set<String> PAGES = Set.of(
            "about", "admin", "cart", "checkout", "congrats", "contact", "course", "courses", "event", "feedback",
            "forgot", "learn", "login", "my-courses", "personal-course", "personal-courses", "profile", "quiz", "signup", "support", "topup", "transactions", "verify");

    @GetMapping({"/", "/index.html"})
    public String home() {
        return "index";
    }

    @GetMapping("/{page}.html")
    public String page(@PathVariable("page") String page) {
        if (!PAGES.contains(page)) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        return page;
    }
}
