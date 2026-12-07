package com.mockProject.group6.service;

import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.Rows;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Achievement badges (Dec update). A learner unlocks them automatically by learning: enrolling, finishing lessons, courses and quizzes,
 * reviewing, earning skill badges, topping up and creating personal courses. Nothing is stored per event: every badge is worked out from
 * data the app already keeps, and the moment a badge is first seen as earned it is written to UserAchievements (so it keeps its date and
 * the learner gets exactly one notification). The skill-assessment badges (Bronze / Silver / Gold) stay in SkillService; two achievements
 * here simply count them.
 */
@Service
public class AchievementService {

    private static final Logger log = LoggerFactory.getLogger(AchievementService.class);

    /** code, group, name, description, bootstrap icon, colour, counter, target. */
    private record Def(String code, String group, String name, String text, String icon, String color, String counter, int target) {
    }

    private static final List<Def> DEFS = List.of(
            new Def("FIRST_STEP", "Getting started", "First Steps", "Enrol in your first course", "bi-rocket-takeoff-fill", "#38bdf8", "enrolled", 1),
            new Def("EXPLORER", "Getting started", "Explorer", "Enrol in 5 courses", "bi-compass-fill", "#22c55e", "enrolled", 5),
            new Def("LESSON_10", "Learning", "On a Roll", "Complete 10 lessons", "bi-play-circle-fill", "#a79bff", "lessons", 10),
            new Def("LESSON_50", "Learning", "Dedicated Learner", "Complete 50 lessons", "bi-fire", "#f97316", "lessons", 50),
            new Def("LESSON_100", "Learning", "Knowledge Machine", "Complete 100 lessons", "bi-lightning-charge-fill", "#eab308", "lessons", 100),
            new Def("COURSE_1", "Courses", "Finisher", "Finish your first course", "bi-patch-check-fill", "#22c55e", "completed", 1),
            new Def("COURSE_3", "Courses", "Triple Threat", "Finish 3 courses", "bi-trophy-fill", "#f59e0b", "completed", 3),
            new Def("COURSE_5", "Courses", "Course Collector", "Finish 5 courses", "bi-award-fill", "#ec4899", "completed", 5),
            new Def("QUIZ_FIRST", "Quizzes", "Quiz Passer", "Pass your first quiz", "bi-check2-circle", "#38bdf8", "quizzes", 1),
            new Def("QUIZ_10", "Quizzes", "Quiz Master", "Pass 10 quizzes", "bi-mortarboard-fill", "#6d5dfc", "quizzes", 10),
            new Def("QUIZ_PERFECT", "Quizzes", "Perfect Score", "Score 100% on a quiz", "bi-bullseye", "#ef4444", "perfect", 1),
            new Def("REVIEWER", "Community", "Voice of the Learner", "Review a course you finished", "bi-chat-heart-fill", "#ec4899", "reviews", 1),
            new Def("SKILL_FIRST", "Skills", "Skill Seeker", "Earn your first skill badge", "bi-stars", "#14b8a6", "skills", 1),
            new Def("SKILL_GOLD", "Skills", "Gold Standard", "Earn a Gold skill badge", "bi-gem", "#facc15", "gold", 1),
            new Def("TOPUP_FIRST", "Account", "Topped Up", "Add money to your balance", "bi-wallet2", "#22c55e", "topups", 1),
            new Def("CREATOR", "Account", "Course Creator", "Create a personal study course", "bi-journal-plus", "#a79bff", "personal", 1));

    private final JdbcTemplate jdbc;
    private final ActivityService act;

    public AchievementService(JdbcTemplate jdbc, ActivityService act) {
        this.jdbc = jdbc;
        this.act = act;
    }

    /** GET /achievements: every badge with its progress, which are earned and when, and which were unlocked by this very call. */
    public Map<String, Object> list(AuthUser me) {
        int uid = me.userId();
        Map<String, Integer> n = counters(uid);
        Map<String, String> have = new HashMap<>();
        boolean first = true;
        try {
            for (Map<String, Object> r : jdbc.queryForList("SELECT Code, EarnedAt FROM UserAchievements WHERE UserId = ?", uid)) {
                have.put(Rows.s(r, "Code"), Rows.ts(r, "EarnedAt"));
                first = false;
            }
        } catch (RuntimeException e) {
            log.warn("UserAchievements is not available yet: {}", e.toString());
            return empty();
        }
        List<Def> fresh = new ArrayList<>();
        for (Def d : DEFS) if (!have.containsKey(d.code()) && n.getOrDefault(d.counter(), 0) >= d.target()) fresh.add(d);
        for (Def d : fresh) {
            try {
                jdbc.update("INSERT INTO UserAchievements (UserId, Code) VALUES (?, ?) ON CONFLICT DO NOTHING", uid, d.code());
                have.put(d.code(), "now");
            } catch (RuntimeException e) {
                log.warn("Could not save achievement {}: {}", d.code(), e.toString());
            }
        }
        // one notification per call: a single badge by name, or one summary when a learner who already has history unlocks several at once
        if (fresh.size() == 1 && !first) act.notify(uid, "New badge unlocked: " + fresh.get(0).name() + "!", "profile.html#achievements");
        else if (fresh.size() > 1) act.notify(uid, "You unlocked " + fresh.size() + " new badges!", "profile.html#achievements");

        List<Map<String, Object>> items = new ArrayList<>();
        int earned = 0;
        for (Def d : DEFS) {
            boolean ok = have.containsKey(d.code());
            if (ok) earned++;
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("code", d.code());
            o.put("group", d.group());
            o.put("name", d.name());
            o.put("description", d.text());
            o.put("icon", d.icon());
            o.put("color", d.color());
            o.put("target", d.target());
            o.put("progress", Math.min(d.target(), n.getOrDefault(d.counter(), 0)));
            o.put("earned", ok);
            o.put("earnedAt", ok ? (fresh.contains(d) ? null : have.get(d.code())) : null);
            o.put("isNew", fresh.contains(d));
            items.add(o);
        }
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("earned", earned);
        out.put("total", DEFS.size());
        out.put("newlyEarned", fresh.stream().map(Def::name).toList());
        out.put("items", items);
        return out;
    }

    private Map<String, Object> empty() {
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("earned", 0);
        out.put("total", DEFS.size());
        out.put("newlyEarned", List.of());
        out.put("items", List.of());
        return out;
    }

    private Map<String, Integer> counters(int uid) {
        Map<String, Integer> n = new HashMap<>();
        n.put("enrolled", count("SELECT COUNT(*) FROM Enrollments WHERE UserId = ?", uid));
        n.put("lessons", count("SELECT COUNT(*) FROM LessonProgress WHERE UserId = ?", uid));
        n.put("completed", count("SELECT COUNT(DISTINCT CourseId) FROM ActivityLogs WHERE UserId = ? AND LogType = 'COMPLETION' AND Action = 'COMPLETED'", uid));
        n.put("quizzes", count("SELECT COUNT(DISTINCT QuizId) FROM QuizAttempts WHERE UserId = ? AND Passed = TRUE", uid));
        n.put("perfect", count("SELECT COUNT(*) FROM QuizAttempts WHERE UserId = ? AND Passed = TRUE AND Score >= 100", uid));
        n.put("reviews", count("SELECT COUNT(*) FROM Reviews WHERE UserId = ?", uid));
        n.put("skills", count("SELECT COUNT(*) FROM UserBadges WHERE UserId = ?", uid));
        n.put("gold", count("SELECT COUNT(*) FROM UserBadges WHERE UserId = ? AND Tier = 'GOLD'", uid));
        n.put("topups", count("SELECT COUNT(*) FROM WalletTransactions WHERE UserId = ? AND Type = 'TOPUP'", uid));
        n.put("personal", count("SELECT COUNT(*) FROM Courses WHERE InstructorId = ? AND IsPersonal = TRUE", uid));
        return n;
    }

    /** A counter whose table does not exist yet (a feature that was never used) simply counts as 0. */
    private int count(String sql, int uid) {
        try {
            Integer v = jdbc.queryForObject(sql, Integer.class, uid);
            return v == null ? 0 : v;
        } catch (RuntimeException e) {
            return 0;
        }
    }
}
