package com.mockProject.group6.service;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.Db;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** Admin console: users, categories, support inbox, logs, reviews and dashboard numbers. */
@Service
public class AdminService {

    private final JdbcTemplate jdbc;
    private final ActivityService act;

    public AdminService(JdbcTemplate jdbc, ActivityService act) {
        this.jdbc = jdbc;
        this.act = act;
    }

    private static void need(boolean ok, String message) {
        if (!ok) throw new ApiException(400, message);
    }

    /* ------------------------------------------------------------------ categories */

    private static Map<String, Object> category(int id, String name) {
        Map<String, Object> o = new LinkedHashMap<>();
        o.put("categoryId", id);
        o.put("name", name);
        return o;
    }

    /** GET /categories */
    public List<Map<String, Object>> categories() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> k : jdbc.queryForList("SELECT CategoryId, Name FROM Categories ORDER BY CategoryId")) out.add(category(Rows.i(k, "CategoryId"), Rows.s(k, "Name")));
        return out;
    }

    public Map<String, Object> addCategory(Map<String, Object> b) {
        String name = In.cut(In.trim(b, "name"), 50);
        need(!name.isEmpty(), "Category name is required");
        if (!jdbc.queryForList("SELECT 1 FROM Categories WHERE LOWER(Name) = LOWER(?)", name).isEmpty()) throw new ApiException(409, "Category already exists");
        try {
            return category(Db.insert(jdbc, "INSERT INTO Categories (Name) VALUES (?)", name), name);
        } catch (DataIntegrityViolationException e) {
            throw new ApiException(409, "Category already exists");
        }
    }

    public Map<String, Object> renameCategory(int id, Map<String, Object> b) {
        if (jdbc.queryForList("SELECT 1 FROM Categories WHERE CategoryId = ?", id).isEmpty()) throw new ApiException(404, "Category not found");
        String name = In.cut(In.trim(b, "name"), 50);
        need(!name.isEmpty(), "Category name is required");
        if (!jdbc.queryForList("SELECT 1 FROM Categories WHERE LOWER(Name) = LOWER(?) AND CategoryId <> ?", name, id).isEmpty()) throw new ApiException(409, "Category already exists");
        jdbc.update("UPDATE Categories SET Name = ? WHERE CategoryId = ?", name, id);
        return category(id, name);
    }

    public void deleteCategory(int id) {
        if (jdbc.queryForList("SELECT 1 FROM Categories WHERE CategoryId = ?", id).isEmpty()) throw new ApiException(404, "Category not found");
        if (!jdbc.queryForList("SELECT 1 FROM Courses WHERE CategoryId = ?", id).isEmpty()) throw new ApiException(409, "Cannot delete a category that has courses");
        jdbc.update("DELETE FROM Categories WHERE CategoryId = ?", id);
    }

    /* ------------------------------------------------------------------ users */

    /** GET /admin/users */
    public List<Map<String, Object>> users() {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT u.UserId, u.FullName, u.Email, u.PasswordHash, u.Role, u.IsAuthor, u.Locked, u.Verified, u.GoogleLinked, u.CreatedAt, "
                        + "(SELECT COUNT(*) FROM Enrollments e JOIN Courses ec ON ec.CourseId = e.CourseId WHERE e.UserId = u.UserId AND ec.IsPersonal = FALSE) AS Enr, "
                        + "(SELECT COUNT(*) FROM Courses c WHERE c.InstructorId = u.UserId AND c.IsPersonal = FALSE) AS Crs FROM Users u ORDER BY u.UserId");
        List<Map<String, Object>> out = new ArrayList<>();
        int owner = ownerId();
        for (Map<String, Object> u : rows) {
            Map<String, Object> o = AccountService.pubUser(u);
            o.put("owner", Rows.i(u, "UserId") == owner);
            o.put("verified", Rows.b(u, "Verified"));
            o.put("createdAt", Rows.ts(u, "CreatedAt"));
            o.put("enrollments", Rows.i(u, "Enr"));
            o.put("courses", Rows.i(u, "Crs"));
            out.add(o);
        }
        return out;
    }

    private Map<String, Object> userRow(int id) {
        List<Map<String, Object>> l = jdbc.queryForList("SELECT UserId, FullName, Email, Role, IsAuthor, Locked FROM Users WHERE UserId = ?", id);
        if (l.isEmpty()) throw new ApiException(404, "User not found");
        return l.get(0);
    }

    /** The original admin is the oldest admin account (the one created with the database). It can never be demoted or banned. */
    private int ownerId() {
        Integer id = jdbc.queryForObject("SELECT MIN(UserId) FROM Users WHERE Role = 'ADMIN' AND IsAuthor = FALSE", Integer.class);
        return id == null ? -1 : id;
    }

    /**
     * PUT /admin/users/{id}/role {role}. Any admin can make a student an admin.
     * Only the original admin can take admin rights away from another admin, and nobody can demote the original admin.
     */
    public void changeRole(AuthUser admin, int id, Map<String, Object> b) {
        Map<String, Object> u = userRow(id);
        if (id == admin.userId()) throw new ApiException(400, "You cannot change your own role");
        String role = In.str(b, "role");
        need("STUDENT".equals(role) || "ADMIN".equals(role), "Invalid role");
        String old = Rows.s(u, "Role");
        if (role.equals(old)) return;
        int owner = ownerId();
        if (id == owner) throw new ApiException(403, "The original admin account cannot be demoted");
        if (Rows.b(u, "IsAuthor")) throw new ApiException(400, "Course author profiles cannot be given a role");
        if ("STUDENT".equals(role) && admin.userId() != owner) throw new ApiException(403, "Only the original admin can remove another admin's rights");
        if ("ADMIN".equals(role) && Rows.b(u, "Locked")) throw new ApiException(400, "Unban this account before making it an admin");
        act.account("ROLE_CHANGED", id, Rows.s(u, "Email"), old + " -> " + role, admin.fullName());
        jdbc.update("UPDATE Users SET Role = ? WHERE UserId = ?", role, id);
    }

    /** PUT /admin/users/{id}/lock {locked}: ban (locked = true) or unban an account. A banned account cannot log in and its open sessions stop working at once. */
    public void lock(AuthUser admin, int id, Map<String, Object> b) {
        Map<String, Object> u = userRow(id);
        if (id == admin.userId()) throw new ApiException(400, "You cannot ban your own account");
        boolean banned = In.bool(b, "locked");
        if (banned) {
            int owner = ownerId();
            if (id == owner) throw new ApiException(403, "The original admin account cannot be banned");
            if ("ADMIN".equals(Rows.s(u, "Role")) && admin.userId() != owner) throw new ApiException(403, "Only the original admin can ban another admin");
        }
        jdbc.update("UPDATE Users SET Locked = ? WHERE UserId = ?", banned, id);
        act.account(banned ? "LOCKED" : "UNLOCKED", id, Rows.s(u, "Email"), null, admin.fullName());
    }

    /* ------------------------------------------------------------------ support inbox */

    /** GET /admin/tickets */
    public List<Map<String, Object>> tickets() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> t : jdbc.queryForList(LearnService.TICKET_SELECT + "ORDER BY t.CreatedAt DESC, t.TicketId DESC")) out.add(LearnService.ticketJson(t));
        return out;
    }

    /** PUT /admin/tickets/{id} {status?, reply?} */
    public Map<String, Object> updateTicket(int id, Map<String, Object> b) {
        List<Map<String, Object>> l = jdbc.queryForList("SELECT TicketId, UserId, Subject, Status FROM SupportTickets WHERE TicketId = ?", id);
        if (l.isEmpty()) throw new ApiException(404, "Ticket not found");
        Map<String, Object> t = l.get(0);
        String status = In.trim(b, "status").isEmpty() ? Rows.s(t, "Status") : In.trim(b, "status");
        need("OPEN".equals(status) || "RESOLVED".equals(status), "Invalid status");
        String reply = In.trim(b, "reply");
        if (!reply.isEmpty()) {
            jdbc.update("UPDATE SupportTickets SET Reply = ?, RepliedAt = LOCALTIMESTAMP WHERE TicketId = ?", In.cut(reply, 1000), id);
            Integer userId = Rows.in(t, "UserId");
            if (userId != null) act.notify(userId, "Support replied to \"" + Rows.s(t, "Subject") + "\"", "support.html#support");
        }
        jdbc.update("UPDATE SupportTickets SET Status = ? WHERE TicketId = ?", status, id);
        return LearnService.ticketJson(jdbc.queryForList(LearnService.TICKET_SELECT + "WHERE t.TicketId = ?", id).get(0));
    }

    /* ------------------------------------------------------------------ logs, reviews, stats */

    /** GET /admin/logs/{type}: latest 500 entries of ACCOUNT, PAYMENT, ENROLLMENT or COMPLETION. */
    public List<Map<String, Object>> logs(String type) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT l.LogId, l.LogType, l.Action, l.UserId, u.FullName AS UserName, l.Email, l.CourseId, l.CourseTitle, l.Amount, l.PaymentMethod, l.Detail, l.ActorName, l.CreatedAt "
                        + "FROM ActivityLogs l LEFT JOIN Users u ON u.UserId = l.UserId WHERE l.LogType = ? ORDER BY l.CreatedAt DESC, l.LogId DESC LIMIT 500", type.toUpperCase());
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> l : rows) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("logId", l.get("LogId") instanceof Number ? ((Number) l.get("LogId")).longValue() : 0L);
            o.put("type", Rows.s(l, "LogType"));
            o.put("action", Rows.s(l, "Action"));
            o.put("userId", Rows.in(l, "UserId"));
            o.put("userName", Rows.sn(l, "UserName"));
            o.put("email", Rows.sn(l, "Email"));
            o.put("courseId", Rows.in(l, "CourseId"));
            o.put("courseTitle", Rows.sn(l, "CourseTitle"));
            o.put("amount", l.get("Amount") == null ? null : Rows.d(l, "Amount"));
            o.put("method", Rows.s(l, "PaymentMethod"));
            o.put("detail", Rows.sn(l, "Detail"));
            o.put("actor", Rows.sn(l, "ActorName"));
            o.put("createdAt", Rows.ts(l, "CreatedAt"));
            out.add(o);
        }
        return out;
    }

    /** GET /admin/reviews: latest 50 */
    public List<Map<String, Object>> reviews() {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "SELECT r.ReviewId, c.Title AS CourseTitle, u.FullName AS UserName, r.Rating, r.Comment, r.CreatedAt FROM Reviews r "
                        + "JOIN Courses c ON c.CourseId = r.CourseId JOIN Users u ON u.UserId = r.UserId ORDER BY r.ReviewId DESC LIMIT 50");
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> r : rows) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("reviewId", Rows.i(r, "ReviewId"));
            o.put("courseTitle", Rows.s(r, "CourseTitle"));
            o.put("userName", Rows.s(r, "UserName"));
            o.put("rating", Rows.d(r, "Rating"));
            o.put("comment", Rows.sn(r, "Comment"));
            o.put("createdAt", Rows.ts(r, "CreatedAt"));
            out.add(o);
        }
        return out;
    }

    /* ------------------------------------------------------------------ revenue */

    /** Money that really came in: paid enrollments in public courses. Free courses and admin enrollments have PricePaid = 0, so they never count. */
    private static final String PAID = "FROM Enrollments e JOIN Courses c ON c.CourseId = e.CourseId WHERE e.PricePaid > 0 AND c.IsPersonal = FALSE ";

    private double sum(String sql, Object... args) {
        Double d = jdbc.queryForObject(sql, Double.class, args);
        return d == null ? 0d : d;
    }

    private static Timestamp at(LocalDate d) {
        return Timestamp.valueOf(d.atStartOfDay());
    }

    /**
     * GET /admin/revenue?range=7d|30d|12m. Revenue per day (7d, 30d) or per month (12m), with empty days/months filled in as 0
     * so the chart has no gaps, plus totals, the change against the previous period of the same length and the best-selling courses.
     */
    public Map<String, Object> revenue(String range) {
        boolean monthly = "12m".equals(range);
        int n = monthly ? 12 : "7d".equals(range) ? 7 : 30;
        LocalDate today = LocalDate.now();
        LocalDate start = monthly ? today.withDayOfMonth(1).minusMonths(11) : today.minusDays(n - 1L);
        LocalDate end = monthly ? today.withDayOfMonth(1).plusMonths(1) : today.plusDays(1); // exclusive
        LocalDate prevStart = monthly ? start.minusMonths(12) : start.minusDays(n);

        String bucket = monthly ? "to_char(e.EnrolledAt, 'YYYY-MM')" : "to_char(e.EnrolledAt, 'YYYY-MM-DD')"; // month or day key, same text as YearMonth/LocalDate.toString()
        Map<String, double[]> byBucket = new LinkedHashMap<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT " + bucket + " AS Bucket, SUM(e.PricePaid) AS Rev, COUNT(*) AS Orders " + PAID
                + "AND e.EnrolledAt >= ? AND e.EnrolledAt < ? GROUP BY " + bucket, at(start), at(end))) {
            byBucket.put(Rows.s(r, "Bucket"), new double[]{Rows.d(r, "Rev"), Rows.d(r, "Orders")});
        }

        DateTimeFormatter dayLabel = DateTimeFormatter.ofPattern("d MMM", Locale.ENGLISH), monthLabel = DateTimeFormatter.ofPattern("MMM yyyy", Locale.ENGLISH);
        List<Map<String, Object>> points = new ArrayList<>();
        double total = 0, orders = 0;
        for (int i = 0; i < n; i++) {
            String key, label;
            if (monthly) {
                YearMonth ym = YearMonth.from(start).plusMonths(i);
                key = ym.toString();
                label = ym.atDay(1).format(monthLabel);
            } else {
                LocalDate d = start.plusDays(i);
                key = d.toString();
                label = d.format(dayLabel);
            }
            double[] v = byBucket.getOrDefault(key, new double[]{0, 0});
            total += v[0];
            orders += v[1];
            Map<String, Object> p = new LinkedHashMap<>();
            p.put("key", key);
            p.put("label", label);
            p.put("revenue", v[0]);
            p.put("orders", (int) v[1]);
            points.add(p);
        }

        double previous = sum("SELECT COALESCE(SUM(e.PricePaid), 0) " + PAID + "AND e.EnrolledAt >= ? AND e.EnrolledAt < ?", at(prevStart), at(start));
        List<Map<String, Object>> top = new ArrayList<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT c.CourseId, c.Title, SUM(e.PricePaid) AS Rev, COUNT(*) AS Sales " + PAID
                + "AND e.EnrolledAt >= ? AND e.EnrolledAt < ? GROUP BY c.CourseId, c.Title ORDER BY SUM(e.PricePaid) DESC, c.CourseId LIMIT 5", at(start), at(end))) {
            Map<String, Object> t = new LinkedHashMap<>();
            t.put("courseId", Rows.i(r, "CourseId"));
            t.put("title", Rows.s(r, "Title"));
            t.put("revenue", Rows.d(r, "Rev"));
            t.put("sales", Rows.i(r, "Sales"));
            top.add(t);
        }

        Map<String, Object> o = new LinkedHashMap<>();
        o.put("range", monthly ? "12m" : n + "d");
        o.put("granularity", monthly ? "month" : "day");
        o.put("from", start.toString());
        o.put("to", today.toString());
        o.put("points", points);
        o.put("total", total);
        o.put("orders", (int) orders);
        o.put("average", orders > 0 ? total / orders : 0d);
        o.put("previous", previous);
        o.put("changePercent", previous > 0 ? Math.round((total - previous) / previous * 1000d) / 10d : null); // null = nothing to compare with
        o.put("allTime", sum("SELECT COALESCE(SUM(e.PricePaid), 0) " + PAID));
        o.put("topCourses", top);
        return o;
    }

    private int count(String sql) {
        Integer n = jdbc.queryForObject(sql, Integer.class);
        return n == null ? 0 : n;
    }

    /** GET /admin/stats */
    public Map<String, Object> stats() {
        Map<String, Object> o = new LinkedHashMap<>();
        o.put("users", count("SELECT COUNT(*) FROM Users"));
        o.put("courses", count("SELECT COUNT(*) FROM Courses WHERE IsPersonal = FALSE"));
        o.put("published", count("SELECT COUNT(*) FROM Courses WHERE Status = 'PUBLISHED'"));
        o.put("pending", count("SELECT COUNT(*) FROM Courses WHERE Status = 'PENDING'"));
        o.put("enrollments", count("SELECT COUNT(*) FROM Enrollments e JOIN Courses c ON c.CourseId = e.CourseId WHERE c.IsPersonal = FALSE"));
        o.put("reviews", count("SELECT COUNT(*) FROM Reviews"));
        o.put("openTickets", count("SELECT COUNT(*) FROM SupportTickets WHERE Status = 'OPEN'"));
        o.put("revenue", sum("SELECT COALESCE(SUM(e.PricePaid), 0) " + PAID));
        List<Map<String, Object>> top = new ArrayList<>();
        for (Map<String, Object> c : jdbc.queryForList(
                "SELECT c.CourseId, c.Title, (SELECT COUNT(*) FROM Enrollments e WHERE e.CourseId = c.CourseId) AS Enrolled "
                        + "FROM Courses c WHERE c.Status = 'PUBLISHED' ORDER BY Enrolled DESC, c.CourseId LIMIT 5")) {
            Map<String, Object> t = new LinkedHashMap<>();
            t.put("courseId", Rows.i(c, "CourseId"));
            t.put("title", Rows.s(c, "Title"));
            t.put("enrolled", Rows.i(c, "Enrolled"));
            top.add(t);
        }
        o.put("topCourses", top);
        return o;
    }
}
