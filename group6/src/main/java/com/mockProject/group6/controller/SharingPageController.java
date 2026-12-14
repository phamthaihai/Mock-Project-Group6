package com.mockProject.group6.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/** The page of the sharing-sessions feature. Own controller, so PageController stays untouched (the exact path wins over "/{page}.html"). */
@Controller
public class SharingPageController {

    @GetMapping("/sessions.html")
    public String sessions() {
        return "sessions";
    }

    @GetMapping("/session.html")
    public String session() {
        return "session";
    }
}
