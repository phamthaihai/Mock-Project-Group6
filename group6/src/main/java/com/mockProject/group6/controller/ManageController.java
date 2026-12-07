package com.mockProject.group6.controller;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.Auth;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.service.CourseService;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * Course editor (sections, lessons, quiz). Admins manage the public courses; a student manages only their own
 * personal (private) courses. The "instructor" role no longer exists.
 */
@RestController
@RequestMapping("/api")
public class ManageController {

    private final Auth auth;
    private final CourseService courses;

    public ManageController(Auth auth, CourseService courses) {
        this.auth = auth;
        this.courses = courses;
    }

    /** Logged in, the course exists, and the caller may manage it. */
    private AuthUser manageCourse(HttpServletRequest req, int courseId) {
        AuthUser me = auth.require(req);
        Map<String, Object> c = courses.row(courseId);
        if (courses.isPersonal(c)) { // private study course: its student owner only, admins included are refused
            if (!courses.ownsPersonal(me, c) && !courses.reviewable(me, c)) throw new ApiException(403, "You can only manage your own personal courses");
            return me;
        }
        if (!me.admin()) throw new ApiException(403, "You can only manage your own courses");
        return me;
    }

    /** Logged in, the course exists, and the caller may EDIT it: an admin, or the student who created it (also after it is public). */
    private AuthUser editCourse(HttpServletRequest req, int courseId) {
        AuthUser me = auth.require(req);
        Map<String, Object> c = courses.row(courseId);
        if (!courses.canEdit(me, c)) throw new ApiException(403, "Only an admin or the creator of this course can edit it");
        return me;
    }

    @GetMapping("/instructor/courses")
    public ResponseEntity<Object> list(HttpServletRequest req) {
        auth.admin(req);
        return Http.ok(courses.views("WHERE c.IsPersonal = FALSE OR c.Status = 'PENDING'"));
    }

    @GetMapping("/instructor/courses/{id}")
    public ResponseEntity<Object> one(HttpServletRequest req, @PathVariable("id") int id) {
        editCourse(req, id);
        return Http.ok(courses.fullCourse(id));
    }

    @PutMapping("/courses/{id}")
    public ResponseEntity<Object> update(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        AuthUser me = editCourse(req, id);
        courses.update(me, id, In.body(body));
        courses.markEdited(me, id);
        return Http.ok(courses.viewOrFail(id));
    }

    @DeleteMapping("/courses/{id}")
    public ResponseEntity<Object> delete(HttpServletRequest req, @PathVariable("id") int id) {
        manageCourse(req, id);
        courses.delete(id);
        return Http.none();
    }

    @PostMapping("/courses/{id}/submit")
    public ResponseEntity<Object> submit(HttpServletRequest req, @PathVariable("id") int id) {
        AuthUser me = manageCourse(req, id);
        return Http.ok(courses.submit(me, id));
    }

    @GetMapping("/courses/{id}/students")
    public ResponseEntity<Object> students(HttpServletRequest req, @PathVariable("id") int id) {
        manageCourse(req, id);
        return Http.ok(courses.students(id));
    }

    @PostMapping("/courses/{id}/sections")
    public ResponseEntity<Object> addSection(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        AuthUser me = editCourse(req, id);
        Object r = courses.addSection(id, In.body(body));
        courses.markEdited(me, id);
        return Http.ok(r);
    }

    @PutMapping("/sections/{id}")
    public ResponseEntity<Object> renameSection(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        Object r = courses.renameSection(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.ok(r);
    }

    @DeleteMapping("/sections/{id}")
    public ResponseEntity<Object> deleteSection(HttpServletRequest req, @PathVariable("id") int id) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        courses.deleteSection(id);
        courses.markEdited(me, cid);
        return Http.none();
    }

    @PostMapping("/sections/{id}/move")
    public ResponseEntity<Object> moveSection(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        courses.moveSection(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.none();
    }

    @PostMapping("/sections/{id}/lessons")
    public ResponseEntity<Object> addLesson(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        Object r = courses.addLesson(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.ok(r);
    }

    @PutMapping("/lessons/{id}")
    public ResponseEntity<Object> updateLesson(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfLesson(id);
        AuthUser me = editCourse(req, cid);
        Object r = courses.updateLesson(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.ok(r);
    }

    @DeleteMapping("/lessons/{id}")
    public ResponseEntity<Object> deleteLesson(HttpServletRequest req, @PathVariable("id") int id) {
        int cid = courses.courseOfLesson(id);
        AuthUser me = editCourse(req, cid);
        courses.deleteLesson(id);
        courses.markEdited(me, cid);
        return Http.none();
    }

    @PostMapping("/lessons/{id}/move")
    public ResponseEntity<Object> moveLesson(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfLesson(id);
        AuthUser me = editCourse(req, cid);
        courses.moveLesson(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.none();
    }

    @PutMapping("/sections/{id}/quiz")
    public ResponseEntity<Object> saveQuiz(HttpServletRequest req, @PathVariable("id") int id, @RequestBody(required = false) Map<String, Object> body) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        courses.saveQuiz(id, In.body(body));
        courses.markEdited(me, cid);
        return Http.none();
    }

    @DeleteMapping("/sections/{id}/quiz")
    public ResponseEntity<Object> deleteQuiz(HttpServletRequest req, @PathVariable("id") int id) {
        int cid = courses.courseOfSection(id);
        AuthUser me = editCourse(req, cid);
        courses.deleteQuiz(id);
        courses.markEdited(me, cid);
        return Http.none();
    }
}
