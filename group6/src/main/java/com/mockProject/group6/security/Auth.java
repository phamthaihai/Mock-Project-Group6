package com.mockProject.group6.security;

import com.mockProject.group6.exception.ApiException;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.stereotype.Component;

/** Who is calling? Controllers use current() for public endpoints, require() for logged-in users and admin() for admin-only ones. */
@Component
public class Auth {

    public static final String ATTR = "skilltrail.user";

    /** The logged-in user or null (guest). */
    public AuthUser current(HttpServletRequest r) {
        Object u = r.getAttribute(ATTR);
        return u instanceof AuthUser ? (AuthUser) u : null;
    }

    /** GUEST, STUDENT or ADMIN. A guest is anybody without a valid login token. */
    public String role(HttpServletRequest r) {
        return Role.of(current(r));
    }

    public AuthUser require(HttpServletRequest r) {
        AuthUser u = current(r);
        if (u == null) throw new ApiException(401, "Please log in or sign up to continue (guests cannot do this)");
        if (u.locked()) throw new ApiException(403, "This account has been banned");
        return u;
    }

    /** Logged-in STUDENT account (admins and guests are refused). */
    public AuthUser student(HttpServletRequest r) {
        AuthUser u = require(r);
        if (u.admin()) throw new ApiException(403, "Students only");
        return u;
    }

    public AuthUser admin(HttpServletRequest r) {
        AuthUser u = require(r);
        if (!u.admin()) throw new ApiException(403, "Admin only");
        return u;
    }
}
