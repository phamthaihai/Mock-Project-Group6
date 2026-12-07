package com.mockProject.group6.security;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * The three kinds of caller SkillTrail knows about.
 * GUEST is not stored in the database: it is simply a request with no valid login token.
 * Only STUDENT and ADMIN are saved in Users.Role.
 */
public final class Role {

    public static final String GUEST = "GUEST";
    public static final String STUDENT = "STUDENT";
    public static final String ADMIN = "ADMIN";

    private Role() {
    }

    /** Role of the caller: GUEST when nobody is logged in. */
    public static String of(AuthUser u) {
        return u == null ? GUEST : u.role();
    }

    /** What each role can do. Same list is shown on database/ROLES.md and returned by GET /api/roles. */
    public static Map<String, List<String>> permissions() {
        List<String> guest = List.of(
                "Browse the home page, about, contact and course catalog",
                "View course details, reviews and free preview lessons",
                "Study every lesson of a free course without an account (progress is not saved)",
                "Send a support ticket",
                "Sign up, log in (email or Google) and reset a forgotten password");
        List<String> student = List.of(
                "Everything a guest can do",
                "Enroll in courses, track progress and take quizzes",
                "Add courses to the cart and check out",
                "Write, edit and delete own reviews",
                "Edit profile, change password, link or unbind Google",
                "See own notifications, enrollments and support tickets",
                "Open full (non-preview) lessons of enrolled courses",
                "Create and manage private personal courses (sections, lessons, quizzes) for own study",
                "Ask an admin to make a personal course public; if it is approved it is listed with the other courses, if not the admin's reason arrives as a notification");
        List<String> admin = List.of(
                "Everything a student can do (enrolls without payment, no cart)",
                "Create, edit, delete, approve or reject courses",
                "Manage sections, lessons and quizzes",
                "Manage categories",
                "View users, ban or unban accounts, make students admins (only the original admin can demote or ban other admins; the original admin is protected)",
                "Handle support tickets, moderate reviews, view logs and stats");
        Map<String, List<String>> m = new LinkedHashMap<>();
        m.put(GUEST, guest);
        m.put(STUDENT, student);
        m.put(ADMIN, admin);
        return m;
    }
}
