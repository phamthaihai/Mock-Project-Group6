package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.security.Role;
import com.mockProject.group6.support.Http;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

/** Public: tells the caller which role they have (GUEST when not logged in) and what each role may do. */
@RestController
@RequestMapping("/api")
public class RoleController {

    private final Auth auth;

    public RoleController(Auth auth) {
        this.auth = auth;
    }

    @GetMapping("/roles")
    public ResponseEntity<Object> roles(HttpServletRequest req) {
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("you", Role.of(auth.current(req)));
        out.put("roles", Role.permissions());
        return Http.ok(out);
    }
}
