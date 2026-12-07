package com.mockProject.group6.service;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Skill-sharing sessions with bookable venue/time slots (Group 6 feature).
 * <p>
 * A session (for example "SQL Knowledge Sharing Session") has several slots, each with a venue, a start time and a capacity.
 * STUDENTS book one slot per session (booking another slot of the same session moves them). ADMINS create sessions, add, edit and
 * delete slots, and see who booked. GUESTS can only watch. Booking locks the slot row, so two people can never take the last seat.
 * Every method that changes data returns the session id; the controller then tells SharingHub so all open browsers refresh.
 */
@Service
public class SharingService {

    private final JdbcTemplate jdbc;

    public SharingService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /* ------------------------------------------------------------------ read */

    /** Every session with its slots, how many seats are taken and (for the caller) what they booked. Admins also get the attendee names. */
    public Map<String, Object> list(AuthUser u) {
        boolean admin = u != null && u.admin();
        List<Map<String, Object>> events = jdbc.queryForList("SELECT EventId, Title, Topic, Description, HostName FROM SharingEvents ORDER BY EventId");
        List<Map<String, Object>> slots = jdbc.queryForList("SELECT s.SlotId, s.EventId, s.Venue, s.StartsAt, s.DurationMin, s.Capacity, COUNT(b.BookingId) AS Booked "
                + "FROM SharingSlots s LEFT JOIN SharingBookings b ON b.SlotId = s.SlotId "
                + "GROUP BY s.SlotId, s.EventId, s.Venue, s.StartsAt, s.DurationMin, s.Capacity ORDER BY s.StartsAt, s.SlotId");
        Set<Integer> mySlots = new HashSet<>();
        if (u != null) {
            for (Map<String, Object> r : jdbc.queryForList("SELECT SlotId FROM SharingBookings WHERE UserId = ?", u.userId())) mySlots.add(Rows.i(r, "SlotId"));
        }
        Map<Integer, List<Map<String, Object>>> attendees = new HashMap<>();
        if (admin) {
            for (Map<String, Object> r : jdbc.queryForList("SELECT b.SlotId, b.CreatedAt, x.UserId, x.FullName, x.Email FROM SharingBookings b JOIN Users x ON x.UserId = b.UserId ORDER BY b.BookingId")) {
                Map<String, Object> a = new LinkedHashMap<>();
                a.put("userId", Rows.i(r, "UserId"));
                a.put("name", Rows.sn(r, "FullName"));
                a.put("email", Rows.sn(r, "Email"));
                a.put("bookedAt", Rows.ts(r, "CreatedAt"));
                attendees.computeIfAbsent(Rows.i(r, "SlotId"), k -> new ArrayList<>()).add(a);
            }
        }
        Map<Integer, List<Map<String, Object>>> byEvent = new HashMap<>();
        for (Map<String, Object> r : slots) {
            int id = Rows.i(r, "SlotId"), cap = Rows.i(r, "Capacity"), booked = Rows.i(r, "Booked");
            Map<String, Object> s = new LinkedHashMap<>();
            s.put("slotId", id);
            s.put("venue", Rows.sn(r, "Venue"));
            s.put("startsAt", Rows.ts(r, "StartsAt"));
            s.put("durationMin", Rows.i(r, "DurationMin"));
            s.put("capacity", cap);
            s.put("booked", booked);
            s.put("left", Math.max(0, cap - booked));
            s.put("mine", mySlots.contains(id));
            if (admin) s.put("attendees", attendees.getOrDefault(id, List.of()));
            byEvent.computeIfAbsent(Rows.i(r, "EventId"), k -> new ArrayList<>()).add(s);
        }
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> r : events) {
            int id = Rows.i(r, "EventId");
            List<Map<String, Object>> list = byEvent.getOrDefault(id, List.of());
            Integer mine = null;
            for (Map<String, Object> s : list) if (Boolean.TRUE.equals(s.get("mine"))) mine = (Integer) s.get("slotId");
            Map<String, Object> e = new LinkedHashMap<>();
            e.put("eventId", id);
            e.put("title", Rows.sn(r, "Title"));
            e.put("topic", Rows.sn(r, "Topic"));
            e.put("description", Rows.sn(r, "Description"));
            e.put("host", Rows.sn(r, "HostName"));
            e.put("myBooking", mine);
            e.put("slots", list);
            out.add(e);
        }
        Map<String, Object> res = new LinkedHashMap<>();
        res.put("role", u == null ? "GUEST" : u.role());
        res.put("events", out);
        return res;
    }

    /* ------------------------------------------------------------------ students */

    /** Book a slot. One booking per session: booking another slot of the same session moves the student there. Returns the session id. */
    @Transactional
    public int book(AuthUser u, int slotId) {
        // lock the slot so two people cannot take its last seat at the same time
        List<Map<String, Object>> s = jdbc.queryForList("SELECT EventId, Capacity, StartsAt, DurationMin FROM SharingSlots WHERE SlotId = ? FOR UPDATE", slotId);
        if (s.isEmpty()) throw new ApiException(404, "That slot no longer exists");
        LocalDateTime endsAt = LocalDateTime.parse(Rows.ts(s.get(0), "StartsAt")).plusMinutes(Rows.i(s.get(0), "DurationMin"));
        if (endsAt.isBefore(LocalDateTime.now())) throw new ApiException(409, "This slot has already ended");
        int eventId = Rows.i(s.get(0), "EventId"), capacity = Rows.i(s.get(0), "Capacity");
        Integer current = firstInt("SELECT SlotId FROM SharingBookings WHERE EventId = ? AND UserId = ?", eventId, u.userId());
        if (current != null && current == slotId) throw new ApiException(409, "You already booked this slot");
        Integer booked = jdbc.queryForObject("SELECT COUNT(*) FROM SharingBookings WHERE SlotId = ?", Integer.class, slotId);
        if (booked != null && booked >= capacity) throw new ApiException(409, "Sorry, this slot just filled up");
        if (current != null) jdbc.update("DELETE FROM SharingBookings WHERE EventId = ? AND UserId = ?", eventId, u.userId());
        try {
            jdbc.update("INSERT INTO SharingBookings(SlotId, EventId, UserId) VALUES (?, ?, ?)", slotId, eventId, u.userId());
        } catch (DuplicateKeyException e) {
            throw new ApiException(409, "You already have a booking in this session");
        }
        return eventId;
    }

    /** Give the seat back. Returns the session id. */
    @Transactional
    public int cancel(AuthUser u, int slotId) {
        int eventId = eventOfSlot(slotId);
        if (jdbc.update("DELETE FROM SharingBookings WHERE SlotId = ? AND UserId = ?", slotId, u.userId()) == 0)
            throw new ApiException(404, "You have no booking for this slot");
        return eventId;
    }

    /* ------------------------------------------------------------------ admins */

    /** New session, optionally with its first slots ({slots:[{venue, startsAt, durationMin, capacity}]}). Returns the session id. */
    @Transactional
    public int createEvent(AuthUser admin, Map<String, Object> b) {
        String title = text(b, "title", 3, 150, "The title");
        String topic = In.trim(b, "topic"), desc = In.trim(b, "description"), host = In.trim(b, "host");
        if (topic.length() > 80) throw new ApiException(400, "The topic must be at most 80 characters");
        if (desc.length() > 1000) throw new ApiException(400, "The description must be at most 1000 characters");
        if (host.length() > 100) throw new ApiException(400, "The host name must be at most 100 characters");
        Integer id = jdbc.queryForObject("INSERT INTO SharingEvents(Title, Topic, Description, HostName, CreatedBy) VALUES (?, ?, ?, ?, ?) RETURNING EventId", Integer.class,
                title, topic.isEmpty() ? null : topic, desc.isEmpty() ? null : desc, host.isEmpty() ? admin.fullName() : host, admin.userId());
        for (Object o : In.list(b, "slots")) {
            if (o instanceof Map<?, ?> m) {
                @SuppressWarnings("unchecked") Map<String, Object> slot = (Map<String, Object>) m;
                insertSlot(id, slot);
            }
        }
        return id;
    }

    /** Add a slot to a session. Returns the session id. */
    @Transactional
    public int addSlot(AuthUser admin, int eventId, Map<String, Object> b) {
        Integer n = jdbc.queryForObject("SELECT COUNT(*) FROM SharingEvents WHERE EventId = ?", Integer.class, eventId);
        if (n == null || n == 0) throw new ApiException(404, "That session no longer exists");
        insertSlot(eventId, b);
        return eventId;
    }

    /** Change a slot's venue, time, duration or capacity (send only what changes). Capacity cannot drop below the seats already taken. */
    @Transactional
    public int updateSlot(AuthUser admin, int slotId, Map<String, Object> b) {
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT EventId, Venue, StartsAt, DurationMin, Capacity FROM SharingSlots WHERE SlotId = ? FOR UPDATE", slotId);
        if (rows.isEmpty()) throw new ApiException(404, "That slot no longer exists");
        Map<String, Object> cur = rows.get(0);
        String venue = b.containsKey("venue") ? text(b, "venue", 1, 100, "The venue") : Rows.sn(cur, "Venue");
        Timestamp when = b.containsKey("startsAt") ? Timestamp.valueOf(when(b, "startsAt")) : Timestamp.valueOf(LocalDateTime.parse(Rows.ts(cur, "StartsAt")));
        int minutes = b.containsKey("durationMin") ? range(b, "durationMin", 15, 480, "The duration (minutes)") : Rows.i(cur, "DurationMin");
        int capacity = b.containsKey("capacity") ? range(b, "capacity", 1, 500, "The capacity") : Rows.i(cur, "Capacity");
        Integer booked = jdbc.queryForObject("SELECT COUNT(*) FROM SharingBookings WHERE SlotId = ?", Integer.class, slotId);
        if (booked != null && capacity < booked)
            throw new ApiException(400, booked + " people already booked this slot, so the capacity cannot be lower than " + booked);
        jdbc.update("UPDATE SharingSlots SET Venue = ?, StartsAt = ?, DurationMin = ?, Capacity = ? WHERE SlotId = ?", venue, when, minutes, capacity, slotId);
        return Rows.i(cur, "EventId");
    }

    /** Delete a slot and its bookings. Returns the session id. */
    @Transactional
    public int deleteSlot(AuthUser admin, int slotId) {
        int eventId = eventOfSlot(slotId);
        jdbc.update("DELETE FROM SharingSlots WHERE SlotId = ?", slotId);
        return eventId;
    }

    /** Delete a whole session with its slots and bookings. */
    @Transactional
    public int deleteEvent(AuthUser admin, int eventId) {
        if (jdbc.update("DELETE FROM SharingEvents WHERE EventId = ?", eventId) == 0) throw new ApiException(404, "That session no longer exists");
        return eventId;
    }

    /** Remove one person from a slot. Returns the session id. */
    @Transactional
    public int removeAttendee(AuthUser admin, int slotId, int userId) {
        int eventId = eventOfSlot(slotId);
        if (jdbc.update("DELETE FROM SharingBookings WHERE SlotId = ? AND UserId = ?", slotId, userId) == 0)
            throw new ApiException(404, "That person has no booking for this slot");
        return eventId;
    }

    /* ------------------------------------------------------------------ helpers */

    private void insertSlot(int eventId, Map<String, Object> b) {
        String venue = text(b, "venue", 1, 100, "The venue");
        Timestamp when = Timestamp.valueOf(when(b, "startsAt"));
        int minutes = b.get("durationMin") == null ? 60 : range(b, "durationMin", 15, 480, "The duration (minutes)");
        int capacity = range(b, "capacity", 1, 500, "The capacity");
        jdbc.update("INSERT INTO SharingSlots(EventId, Venue, StartsAt, DurationMin, Capacity) VALUES (?, ?, ?, ?, ?)", eventId, venue, when, minutes, capacity);
    }

    private int eventOfSlot(int slotId) {
        Integer id = firstInt("SELECT EventId FROM SharingSlots WHERE SlotId = ?", slotId);
        if (id == null) throw new ApiException(404, "That slot no longer exists");
        return id;
    }

    private Integer firstInt(String sql, Object... args) {
        List<Integer> l = jdbc.queryForList(sql, Integer.class, args);
        return l.isEmpty() ? null : l.get(0);
    }

    private static String text(Map<String, Object> b, String key, int min, int max, String label) {
        String v = In.trim(b, key);
        if (v.length() < min || v.length() > max)
            throw new ApiException(400, label + (min <= 1 ? " is required (at most " + max + " characters)" : " must be " + min + " to " + max + " characters"));
        return v;
    }

    private static int range(Map<String, Object> b, String key, int min, int max, String label) {
        Integer v = In.intv(b, key);
        if (v == null || v < min || v > max) throw new ApiException(400, label + " must be a number from " + min + " to " + max);
        return v;
    }

    /** "2026-12-05T09:00" (what a datetime-local field sends) or with seconds. */
    private static LocalDateTime when(Map<String, Object> b, String key) {
        String v = In.trim(b, key);
        try {
            return LocalDateTime.parse(v.length() > 19 ? v.substring(0, 19) : v);
        } catch (DateTimeParseException e) {
            throw new ApiException(400, "Pick a valid date and time");
        }
    }
}
