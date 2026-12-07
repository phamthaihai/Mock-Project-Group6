package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.service.CourseService;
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

/**
 * Personal courses: private study courses a STUDENT creates for themselves (admins and guests cannot).
 * Listing and creating live here; editing, deleting and the sections/lessons/quiz editor reuse the
 * ManageController endpoints (GET /instructor/courses/{id}, PUT/DELETE /courses/{id}, /sections, /lessons),
 * which accept the owner of a personal course. Studying uses the normal learn endpoints.
 */
@RestController
@RequestMapping("/api")
public class PersonalCourseController {

    private final Auth auth;
    private final CourseService courses;

    public PersonalCourseController(Auth auth, CourseService courses) {
        this.auth = auth;
        this.courses = courses;
    }

    @GetMapping("/personal/courses")
    public ResponseEntity<Object> mine(HttpServletRequest req) {
        AuthUser me = auth.student(req);
        return Http.ok(courses.personalViews(me.userId()));
    }

    /** Ask an admin to make the course public. */
    @PostMapping("/personal/courses/{id}/publish")
    public ResponseEntity<Object> publish(HttpServletRequest req, @PathVariable("id") int id) {
        AuthUser me = auth.student(req);
        return Http.ok(courses.requestPublic(me, id));
    }

    /** Withdraw the request, or take a public course back to private. */
    @PostMapping("/personal/courses/{id}/unpublish")
    public ResponseEntity<Object> unpublish(HttpServletRequest req, @PathVariable("id") int id) {
        AuthUser me = auth.student(req);
        return Http.ok(courses.makePrivate(me, id));
    }

    @PostMapping("/personal/courses")
    public ResponseEntity<Object> create(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        AuthUser me = auth.student(req);
        return Http.ok(courses.createPersonal(me, In.body(body)));
    }
}
