package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.SharingHub;
import com.mockProject.group6.service.SharingService;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.util.Map;

/**
 * Skill-sharing sessions with live slot booking (Group 6 feature).
 * Anyone can read the list and open the live stream; students book and cancel; admins manage sessions and slots.
 * After every change the hub pushes an "update" to all open browsers.
 */
@RestController
@RequestMapping("/api/sessions")
public class SharingController {

    private final Auth auth;
    private final SharingService sessions;
    private final SharingHub hub;

    public SharingController(Auth auth, SharingService sessions, SharingHub hub) {
        this.auth = auth;
        this.sessions = sessions;
        this.hub = hub;
    }

    /** All sessions with their slots (seats left, my booking; admins also see who booked). Guests may call this. */
    @GetMapping
    public ResponseEntity<Object> list(HttpServletRequest req) {
        return Http.ok(sessions.list(auth.current(req)));
    }

    /** Live stream (Server-Sent Events): "update" whenever a slot changes, "presence" with the number of open pages. */
    @GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter stream(HttpServletResponse res) {
        res.setHeader("Cache-Control", "no-cache");
        res.setHeader("X-Accel-Buffering", "no"); // do not let a proxy hold the messages back
        return hub.subscribe();
    }

    /** Student: take a seat in a slot (moves the student if they already booked another slot of the same session). */
    @PostMapping("/slots/{slotId}/book")
    public ResponseEntity<Object> book(HttpServletRequest req, @PathVariable("slotId") int slotId) {
        hub.publish("booking", sessions.book(auth.student(req), slotId));
        return Http.none();
    }

    /** Student: give the seat back. */
    @DeleteMapping("/slots/{slotId}/book")
    public ResponseEntity<Object> cancel(HttpServletRequest req, @PathVariable("slotId") int slotId) {
        hub.publish("cancel", sessions.cancel(auth.student(req), slotId));
        return Http.none();
    }

    /** Admin: new session, optionally with {slots:[...]}. */
    @PostMapping
    public ResponseEntity<Object> createEvent(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        int id = sessions.createEvent(auth.admin(req), In.body(body));
        hub.publish("event", id);
        return Http.ok(Map.of("eventId", id));
    }

    /** Admin: add a slot {venue, startsAt, durationMin, capacity}. */
    @PostMapping("/{eventId}/slots")
    public ResponseEntity<Object> addSlot(HttpServletRequest req, @PathVariable("eventId") int eventId, @RequestBody(required = false) Map<String, Object> body) {
        hub.publish("slot", sessions.addSlot(auth.admin(req), eventId, In.body(body)));
        return Http.none();
    }

    /** Admin: change a slot (send only the fields that change). */
    @PutMapping("/slots/{slotId}")
    public ResponseEntity<Object> updateSlot(HttpServletRequest req, @PathVariable("slotId") int slotId, @RequestBody(required = false) Map<String, Object> body) {
        hub.publish("slot", sessions.updateSlot(auth.admin(req), slotId, In.body(body)));
        return Http.none();
    }

    /** Admin: delete a slot and its bookings. */
    @DeleteMapping("/slots/{slotId}")
    public ResponseEntity<Object> deleteSlot(HttpServletRequest req, @PathVariable("slotId") int slotId) {
        hub.publish("slot", sessions.deleteSlot(auth.admin(req), slotId));
        return Http.none();
    }

    /** Admin: remove one person from a slot. */
    @DeleteMapping("/slots/{slotId}/bookings/{userId}")
    public ResponseEntity<Object> removeAttendee(HttpServletRequest req, @PathVariable("slotId") int slotId, @PathVariable("userId") int userId) {
        hub.publish("cancel", sessions.removeAttendee(auth.admin(req), slotId, userId));
        return Http.none();
    }

    /** Admin: delete a whole session. */
    @DeleteMapping("/{eventId}")
    public ResponseEntity<Object> deleteEvent(HttpServletRequest req, @PathVariable("eventId") int eventId) {
        hub.publish("event", sessions.deleteEvent(auth.admin(req), eventId));
        return Http.none();
    }
}
