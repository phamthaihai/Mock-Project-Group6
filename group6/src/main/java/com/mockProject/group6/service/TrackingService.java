package com.mockProject.group6.service;

import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.ClientInfo;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import jakarta.annotation.PreDestroy;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Admin tracking: login history (date, time, IP, location, device) and the pages users open.
 * Writes happen on a background thread, so a slow location lookup never slows a login or a page load.
 */
@Service
public class TrackingService {

    private static final Logger log = LoggerFactory.getLogger(TrackingService.class);

    private final JdbcTemplate jdbc;
    private final GeoService geo;
    private final ExecutorService pool = Executors.newFixedThreadPool(2, r -> {
        Thread t = new Thread(r, "tracking");
        t.setDaemon(true);
        return t;
    });

    public TrackingService(JdbcTemplate jdbc, GeoService geo) {
        this.jdbc = jdbc;
        this.geo = geo;
    }

    @PreDestroy
    void stop() {
        pool.shutdown();
    }

    /** status = SUCCESS / FAILED / BLOCKED, method = PASSWORD / GOOGLE. userId and email may be null (unknown account). */
    public void login(Integer userId, String email, String status, String method, HttpServletRequest req) {
        String ip = ClientInfo.ip(req), ua = ClientInfo.userAgent(req), mail = In.cut(email, 150);
        pool.submit(() -> {
            try {
                String where = geo.locate(ip);
                jdbc.update("INSERT INTO LoginHistory (UserId, Email, Status, Method, IpAddress, Location, UserAgent) VALUES (?, ?, ?, ?, ?, ?, ?)",
                        userId, mail, status, method, ip, In.cut(where, 150), ua);
            } catch (Exception e) {
                log.warn("Could not save login history: {}", e.toString());
            }
        });
    }

    /** One page view. url is the path (for example /course.html?id=3); the caller may be a guest (me == null). */
    public void page(AuthUser me, String url, String title, HttpServletRequest req) {
        String u = url == null ? "" : url.trim();
        if (!u.startsWith("/") || u.startsWith("//") || u.startsWith("/api") || u.chars().anyMatch(Character::isISOControl)) return;
        String ip = ClientInfo.ip(req), t = In.cut(title == null ? null : title.trim(), 150), path = In.cut(u, 300);
        Integer id = me == null ? null : me.userId();
        String mail = me == null ? null : me.email();
        pool.submit(() -> {
            try {
                String where = geo.locate(ip);
                jdbc.update("INSERT INTO PageViews (UserId, Email, Url, Title, IpAddress, Location) VALUES (?, ?, ?, ?, ?, ?)",
                        id, mail, path, t, ip, In.cut(where, 150));
            } catch (Exception e) {
                log.warn("Could not save page view: {}", e.toString());
            }
        });
    }

    /** GET /admin/tracking/logins: latest 500 */
    public List<Map<String, Object>> logins() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> l : jdbc.queryForList(
                "SELECT h.LoginId, h.UserId, u.FullName AS UserName, h.Email, h.Status, h.Method, h.IpAddress, h.Location, h.UserAgent, h.CreatedAt "
                        + "FROM LoginHistory h LEFT JOIN Users u ON u.UserId = h.UserId ORDER BY h.CreatedAt DESC, h.LoginId DESC LIMIT 500")) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("loginId", l.get("LoginId") instanceof Number ? ((Number) l.get("LoginId")).longValue() : 0L);
            o.put("userId", Rows.in(l, "UserId"));
            o.put("userName", Rows.sn(l, "UserName"));
            o.put("email", Rows.sn(l, "Email"));
            o.put("status", Rows.s(l, "Status"));
            o.put("method", Rows.s(l, "Method"));
            o.put("ip", Rows.sn(l, "IpAddress"));
            o.put("location", Rows.sn(l, "Location"));
            o.put("userAgent", Rows.sn(l, "UserAgent"));
            o.put("createdAt", Rows.ts(l, "CreatedAt"));
            out.add(o);
        }
        return out;
    }

    /** GET /admin/tracking/pages: latest 500 */
    public List<Map<String, Object>> pages() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> l : jdbc.queryForList(
                "SELECT v.ViewId, v.UserId, u.FullName AS UserName, v.Email, v.Url, v.Title, v.IpAddress, v.Location, v.CreatedAt "
                        + "FROM PageViews v LEFT JOIN Users u ON u.UserId = v.UserId ORDER BY v.CreatedAt DESC, v.ViewId DESC LIMIT 500")) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("viewId", l.get("ViewId") instanceof Number ? ((Number) l.get("ViewId")).longValue() : 0L);
            o.put("userId", Rows.in(l, "UserId"));
            o.put("userName", Rows.sn(l, "UserName"));
            o.put("email", Rows.sn(l, "Email"));
            o.put("url", Rows.s(l, "Url"));
            o.put("title", Rows.sn(l, "Title"));
            o.put("ip", Rows.sn(l, "IpAddress"));
            o.put("location", Rows.sn(l, "Location"));
            o.put("createdAt", Rows.ts(l, "CreatedAt"));
            out.add(o);
        }
        return out;
    }
}
