package com.mockProject.group6.service;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Skill assessments, badges and the learning roadmap (Group 6 feature).
 * <p>
 * A skill is one course category. Its assessment is a 10-question quiz. The score earns a badge: BRONZE from 60%, SILVER from 80%,
 * GOLD from 90%. Only the best badge is kept. The roadmap lists the category's published courses by course authors and admins (never
 * courses a learner made, even if approved later) as three stages
 * (Beginner, Intermediate, Advanced) with the learner's progress. Progress per course comes from CourseService.progress(), the same
 * number "My Courses" shows. Nothing here changes how courses, quizzes or enrollments work.
 */
@Service
public class SkillService {

    public static final int BRONZE = 60, SILVER = 80, GOLD = 90;
    private static final String[] LEVELS = {"Beginner", "Intermediate", "Advanced"};
    private static final String[] STAGES = {"Foundation", "Practitioner", "Expert"};
    private static final String[] DIFFICULTY = {"", "Easy", "Medium", "Hard"};

    private final JdbcTemplate jdbc;
    private final CourseService courses;

    public SkillService(JdbcTemplate jdbc, CourseService courses) {
        this.jdbc = jdbc;
        this.courses = courses;
    }

    /* ------------------------------------------------------------------ scoring rules */

    /** BRONZE, SILVER or GOLD for a score in percent, null below the Bronze line. */
    public static String tierFor(int score) {
        return score >= GOLD ? "GOLD" : score >= SILVER ? "SILVER" : score >= BRONZE ? "BRONZE" : null;
    }

    public static int rank(String tier) {
        return "GOLD".equals(tier) ? 3 : "SILVER".equals(tier) ? 2 : "BRONZE".equals(tier) ? 1 : 0;
    }

    /** Where the score says the learner should start: Beginner, Intermediate or Advanced. */
    public static String levelFor(int score) {
        return score >= SILVER ? "Advanced" : score >= BRONZE ? "Intermediate" : "Beginner";
    }

    private static int levelIndex(String level) {
        for (int i = 0; i < LEVELS.length; i++) if (LEVELS[i].equalsIgnoreCase(level)) return i;
        return 0;
    }

    private static String tierLabel(String tier) {
        return tier == null ? "" : tier.charAt(0) + tier.substring(1).toLowerCase();
    }

    private static List<Map<String, Object>> tiers() {
        List<Map<String, Object>> out = new ArrayList<>();
        String[] names = {"BRONZE", "SILVER", "GOLD"};
        int[] mins = {BRONZE, SILVER, GOLD};
        for (int i = 0; i < names.length; i++) {
            Map<String, Object> t = new LinkedHashMap<>();
            t.put("tier", names[i]);
            t.put("min", mins[i]);
            out.add(t);
        }
        return out;
    }

    /* ------------------------------------------------------------------ roadmap */

    /** GET /skills/roadmap: every skill with the learner's badge, assessment result, stages and progress. */
    public Map<String, Object> roadmap(AuthUser me) {
        Ctx c = load(me);
        List<Map<String, Object>> skills = new ArrayList<>();
        for (Map<String, Object> s : c.skills) skills.add(view(s, c));
        int assessed = 0, badges = 0, gold = 0, sum = 0, counted = 0;
        for (Map<String, Object> v : skills) {
            if (((Map<?, ?>) v.get("assessment")).get("best") != null) assessed++;
            Object b = v.get("badge");
            if (b instanceof Map) {
                badges++;
                if ("GOLD".equals(((Map<?, ?>) b).get("tier"))) gold++;
            }
            Map<?, ?> p = (Map<?, ?>) v.get("progress");
            if ((Integer) p.get("courses") > 0) {
                sum += (Integer) p.get("percent");
                counted++;
            }
        }
        Map<String, Object> summary = new LinkedHashMap<>();
        summary.put("totalSkills", skills.size());
        summary.put("assessed", assessed);
        summary.put("badges", badges);
        summary.put("goldBadges", gold);
        summary.put("overallPercent", counted == 0 ? 0 : (int) Math.round((double) sum / counted));
        summary.put("recommended", recommended(skills));
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("summary", summary);
        out.put("tiers", tiers());
        out.put("skills", skills);
        return out;
    }

    /** The single best "do this next" across all skills: continue a started course, then a first skill check, then a new course, then a retake. */
    @SuppressWarnings("unchecked")
    private Map<String, Object> recommended(List<Map<String, Object>> skills) {
        for (String want : new String[]{"continue", "firstCheck", "start", "assessment"}) {
            for (Map<String, Object> v : skills) {
                Map<String, Object> next = (Map<String, Object>) v.get("next");
                String type = (String) next.get("type");
                boolean neverTested = ((Map<String, Object>) v.get("assessment")).get("best") == null;
                String kind = "assessment".equals(type) && neverTested ? "firstCheck" : type;
                if (!want.equals(kind)) continue;
                Map<String, Object> r = new LinkedHashMap<>(next);
                r.put("skillId", v.get("skillId"));
                r.put("skillName", v.get("name"));
                return r;
            }
        }
        return null;
    }

    /** Everything needed to build the views, loaded with a handful of queries. */
    private static final class Ctx {
        List<Map<String, Object>> skills;
        Map<Integer, List<Map<String, Object>>> coursesByCategory = new HashMap<>();
        Map<Integer, Map<String, Object>> attempts = new HashMap<>();
        Map<Integer, Map<String, Object>> badges = new HashMap<>();
    }

    private Ctx load(AuthUser me) {
        Ctx c = new Ctx();
        c.skills = jdbc.queryForList("SELECT s.SkillId, s.CategoryId, s.Name, s.Description, s.Icon, s.Color, g.Name AS CategoryName, "
                + "(SELECT COUNT(*) FROM SkillQuestions q WHERE q.SkillId = s.SkillId) AS Questions "
                + "FROM Skills s JOIN Categories g ON g.CategoryId = s.CategoryId ORDER BY s.SkillId");
        Set<Integer> enrolled = new HashSet<>(jdbc.queryForList("SELECT CourseId FROM Enrollments WHERE UserId = ?", Integer.class, me.userId()));
        Map<Integer, Integer> lessons = new HashMap<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT s.CourseId, COUNT(*) AS N FROM Lessons l JOIN Sections s ON s.SectionId = l.SectionId GROUP BY s.CourseId")) {
            lessons.put(Rows.i(r, "CourseId"), Rows.i(r, "N"));
        }
        for (Map<String, Object> r : jdbc.queryForList("SELECT c.CourseId, c.CategoryId, g.Name AS CategoryName, c.Title, c.CourseLevel, c.Price, c.ImageUrl "
                + "FROM Courses c JOIN Categories g ON g.CategoryId = c.CategoryId JOIN Users i ON i.UserId = c.InstructorId "
                + "WHERE c.Status = 'PUBLISHED' AND c.IsPersonal = FALSE AND (i.IsAuthor = TRUE OR i.Role = 'ADMIN') " // learner-made courses (even once published) are not part of a roadmap
                + "ORDER BY c.CategoryId, CASE c.CourseLevel WHEN 'Beginner' THEN 1 WHEN 'Intermediate' THEN 2 ELSE 3 END, c.CourseId")) {
            int id = Rows.i(r, "CourseId");
            boolean en = enrolled.contains(id);
            int percent = 0, done = 0;
            if (en) { // same number as "My Courses": completed lessons + passed section quizzes
                Map<String, Object> p = courses.progress(id, me.userId());
                percent = (Integer) p.get("percent");
                done = ((List<?>) p.get("completed")).size();
            }
            Map<String, Object> v = new LinkedHashMap<>();
            v.put("courseId", id);
            v.put("title", Rows.s(r, "Title"));
            v.put("level", Rows.s(r, "CourseLevel"));
            v.put("price", Rows.d(r, "Price"));
            v.put("imageUrl", Rows.s(r, "ImageUrl"));
            v.put("category", Rows.sn(r, "CategoryName"));
            v.put("lessons", lessons.getOrDefault(id, 0));
            v.put("doneLessons", done);
            v.put("percent", percent);
            v.put("enrolled", en);
            v.put("completed", percent >= 100);
            c.coursesByCategory.computeIfAbsent(Rows.i(r, "CategoryId"), k -> new ArrayList<>()).add(v);
        }
        for (Map<String, Object> r : jdbc.queryForList("SELECT SkillId, COUNT(*) AS N, MAX(Score) AS Best, MAX(CreatedAt) AS LastAt FROM SkillAttempts WHERE UserId = ? GROUP BY SkillId", me.userId())) {
            c.attempts.put(Rows.i(r, "SkillId"), r);
        }
        for (Map<String, Object> r : jdbc.queryForList("SELECT SkillId, Tier, Score, EarnedAt FROM UserBadges WHERE UserId = ?", me.userId())) {
            c.badges.put(Rows.i(r, "SkillId"), r);
        }
        return c;
    }

    private Map<String, Object> view(Map<String, Object> s, Ctx c) {
        int skillId = Rows.i(s, "SkillId");
        List<Map<String, Object>> list = c.coursesByCategory.getOrDefault(Rows.i(s, "CategoryId"), new ArrayList<>());
        Map<String, Object> a = c.attempts.get(skillId), bd = c.badges.get(skillId);
        int tries = a == null ? 0 : Rows.i(a, "N");
        Integer best = a == null ? null : Rows.in(a, "Best");

        Map<String, Object> assessment = new LinkedHashMap<>();
        assessment.put("attempts", tries);
        assessment.put("best", best);
        assessment.put("level", best == null ? null : levelFor(best));
        assessment.put("lastAt", a == null ? null : Rows.ts(a, "LastAt"));

        Map<String, Object> badge = null;
        if (bd != null) {
            badge = new LinkedHashMap<>();
            badge.put("tier", Rows.s(bd, "Tier"));
            badge.put("score", Rows.i(bd, "Score"));
            badge.put("earnedAt", Rows.ts(bd, "EarnedAt"));
        }

        int suggested = best == null ? 0 : levelIndex(levelFor(best));
        List<Map<String, Object>> stages = new ArrayList<>();
        for (int i = 0; i < LEVELS.length; i++) {
            List<Map<String, Object>> in = new ArrayList<>();
            for (Map<String, Object> v : list) if (LEVELS[i].equals(v.get("level"))) in.add(v);
            Map<String, Object> st = new LinkedHashMap<>();
            st.put("level", LEVELS[i]);
            st.put("label", STAGES[i]);
            st.put("index", i + 1);
            st.put("suggested", i == suggested);
            st.put("courses", in);
            st.put("percent", in.isEmpty() ? null : average(in));
            st.put("status", in.isEmpty() ? "empty" : allDone(in) ? "done" : anyStarted(in) ? "active" : "todo");
            stages.add(st);
        }

        int done = 0;
        for (Map<String, Object> v : list) if (Boolean.TRUE.equals(v.get("completed"))) done++;
        Map<String, Object> progress = new LinkedHashMap<>();
        progress.put("percent", list.isEmpty() ? 0 : average(list));
        progress.put("courses", list.size());
        progress.put("completedCourses", done);

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("skillId", skillId);
        out.put("name", Rows.s(s, "Name"));
        out.put("description", Rows.sn(s, "Description"));
        out.put("icon", Rows.s(s, "Icon"));
        out.put("color", Rows.s(s, "Color"));
        out.put("category", Rows.sn(s, "CategoryName"));
        out.put("questionCount", Rows.i(s, "Questions"));
        out.put("assessment", assessment);
        out.put("badge", badge);
        out.put("progress", progress);
        out.put("stages", stages);
        out.put("next", next(list, tries, best, badge, suggested));
        return out;
    }

    private static int average(List<Map<String, Object>> l) {
        double sum = 0;
        for (Map<String, Object> v : l) sum += (Integer) v.get("percent");
        return (int) Math.round(sum / l.size());
    }

    private static boolean allDone(List<Map<String, Object>> l) {
        for (Map<String, Object> v : l) if (!Boolean.TRUE.equals(v.get("completed"))) return false;
        return true;
    }

    private static boolean anyStarted(List<Map<String, Object>> l) {
        for (Map<String, Object> v : l) if ((Integer) v.get("percent") > 0) return true;
        return false;
    }

    /** What to do next in this skill: continue a started course, take the first skill check, start the next course, or retake the check. */
    private static Map<String, Object> next(List<Map<String, Object>> list, int tries, Integer best, Map<String, Object> badge, int suggestedStage) {
        for (Map<String, Object> v : list) {
            int p = (Integer) v.get("percent");
            if (Boolean.TRUE.equals(v.get("enrolled")) && p > 0 && p < 100) return step("continue", v, "Pick up where you stopped (" + p + "% done)");
        }
        if (tries == 0) return step("assessment", null, "Take the skill check to find the right place to start");
        Map<String, Object> pick = null;
        for (Map<String, Object> v : list) { // first unfinished course at or above the suggested stage; if there is none, the highest unfinished one
            if (Boolean.TRUE.equals(v.get("completed"))) continue;
            pick = v;
            if (levelIndex((String) v.get("level")) >= suggestedStage) break;
        }
        if (pick != null) return step("start", pick, "Fits your " + levelFor(best == null ? 0 : best) + " result");
        String tier = badge == null ? null : (String) badge.get("tier");
        if (!"GOLD".equals(tier)) return step("assessment", null, "Retake the skill check to " + (tier == null ? "earn your first badge" : "upgrade your badge"));
        return step("done", null, "You have mastered this skill");
    }

    private static Map<String, Object> step(String type, Map<String, Object> course, String reason) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("type", type);
        m.put("reason", reason);
        if (course != null) {
            m.put("courseId", course.get("courseId"));
            m.put("title", course.get("title"));
        } else {
            m.put("title", "assessment".equals(type) ? "Take the skill check" : "All done");
        }
        return m;
    }

    /* ------------------------------------------------------------------ assessment */

    private Map<String, Object> skillRow(int skillId) {
        List<Map<String, Object>> r = jdbc.queryForList("SELECT s.SkillId, s.CategoryId, s.Name, s.Description, s.Icon, s.Color, g.Name AS CategoryName, "
                + "(SELECT COUNT(*) FROM SkillQuestions q WHERE q.SkillId = s.SkillId) AS Questions FROM Skills s JOIN Categories g ON g.CategoryId = s.CategoryId WHERE s.SkillId = ?", skillId);
        if (r.isEmpty()) throw new ApiException(404, "Skill not found");
        return r.get(0);
    }

    /** GET /skills/{id}/quiz: the questions WITHOUT the answers. Easy ones first; the order inside a difficulty and the options are shuffled each time. */
    public Map<String, Object> quiz(AuthUser me, int skillId) {
        Map<String, Object> s = skillRow(skillId);
        List<Map<String, Object>> qs = jdbc.queryForList("SELECT QuestionId, QuestionText, Difficulty FROM SkillQuestions WHERE SkillId = ? ORDER BY Position, QuestionId", skillId);
        if (qs.isEmpty()) throw new ApiException(404, "This skill has no questions yet");
        Map<Integer, List<Map<String, Object>>> byQuestion = new HashMap<>();
        for (Map<String, Object> o : jdbc.queryForList("SELECT o.OptionId, o.QuestionId, o.OptionText FROM SkillOptions o JOIN SkillQuestions q ON q.QuestionId = o.QuestionId WHERE q.SkillId = ?", skillId)) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("optionId", Rows.i(o, "OptionId"));
            m.put("text", Rows.s(o, "OptionText"));
            byQuestion.computeIfAbsent(Rows.i(o, "QuestionId"), k -> new ArrayList<>()).add(m);
        }
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> q : qs) {
            List<Map<String, Object>> opts = new ArrayList<>(byQuestion.getOrDefault(Rows.i(q, "QuestionId"), new ArrayList<>()));
            Collections.shuffle(opts);
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("questionId", Rows.i(q, "QuestionId"));
            m.put("text", Rows.s(q, "QuestionText"));
            m.put("level", Rows.i(q, "Difficulty"));
            m.put("options", opts);
            out.add(m);
        }
        Collections.shuffle(out);
        out.sort(Comparator.comparingInt(m -> (Integer) m.get("level"))); // stable: keeps the shuffled order inside each difficulty

        Map<String, Object> mine = view(s, load(me));
        Map<String, Object> o = new LinkedHashMap<>();
        o.put("skillId", skillId);
        o.put("name", Rows.s(s, "Name"));
        o.put("description", Rows.sn(s, "Description"));
        o.put("icon", Rows.s(s, "Icon"));
        o.put("color", Rows.s(s, "Color"));
        o.put("questionCount", out.size());
        o.put("tiers", tiers());
        o.put("assessment", mine.get("assessment"));
        o.put("badge", mine.get("badge"));
        o.put("tracked", !me.admin());
        o.put("questions", out);
        return o;
    }

    /** POST /skills/{id}/attempts {answers:{questionId: optionId}}. Unanswered questions count as wrong. Admins can try it, but nothing is saved. */
    @Transactional
    public Map<String, Object> attempt(AuthUser me, int skillId, Map<String, Object> b) {
        Map<String, Object> s = skillRow(skillId);
        Object raw = b.get("answers");
        Map<?, ?> ans = raw instanceof Map ? (Map<?, ?>) raw : Map.of();
        if (ans.isEmpty()) throw new ApiException(400, "Answer at least one question before submitting");
        List<Map<String, Object>> key = jdbc.queryForList("SELECT q.QuestionId, q.Difficulty, q.Explanation, o.OptionId AS CorrectId FROM SkillQuestions q "
                + "JOIN SkillOptions o ON o.QuestionId = q.QuestionId AND o.IsCorrect = TRUE WHERE q.SkillId = ?", skillId);
        if (key.isEmpty()) throw new ApiException(404, "This skill has no questions yet");

        int ok = 0;
        int[] right = new int[4], total = new int[4];
        Map<String, Object> correct = new LinkedHashMap<>(), explain = new LinkedHashMap<>();
        for (Map<String, Object> k : key) {
            int qid = Rows.i(k, "QuestionId"), d = Math.max(1, Math.min(3, Rows.i(k, "Difficulty"))), good = Rows.i(k, "CorrectId");
            Integer picked = In.toInt(ans.get(String.valueOf(qid)));
            total[d]++;
            if (picked != null && picked == good) {
                ok++;
                right[d]++;
            }
            correct.put(String.valueOf(qid), good);
            explain.put(String.valueOf(qid), Rows.sn(k, "Explanation"));
        }
        int score = (int) Math.round(100.0 * ok / key.size());
        String tier = tierFor(score);
        boolean tracked = !me.admin();

        boolean isNew = false, upgraded = false;
        String badgeTier = tier;
        int used = 0;
        if (tracked) {
            jdbc.update("INSERT INTO SkillAttempts (UserId, SkillId, Score, Correct, Total, Tier) VALUES (?, ?, ?, ?, ?, ?)", me.userId(), skillId, score, ok, key.size(), tier);
            used = jdbc.queryForObject("SELECT COUNT(*) FROM SkillAttempts WHERE UserId = ? AND SkillId = ?", Integer.class, me.userId(), skillId);
            List<Map<String, Object>> cur = jdbc.queryForList("SELECT Tier, Score FROM UserBadges WHERE UserId = ? AND SkillId = ?", me.userId(), skillId);
            if (!cur.isEmpty()) badgeTier = Rows.s(cur.get(0), "Tier"); // keep the best badge ever earned
            if (tier != null && cur.isEmpty()) {
                jdbc.update("INSERT INTO UserBadges (UserId, SkillId, Tier, Score) VALUES (?, ?, ?, ?)", me.userId(), skillId, tier, score);
                isNew = true;
                badgeTier = tier;
            } else if (tier != null && rank(tier) > rank(badgeTier)) {
                jdbc.update("UPDATE UserBadges SET Tier = ?, Score = ?, EarnedAt = LOCALTIMESTAMP WHERE UserId = ? AND SkillId = ?", tier, score, me.userId(), skillId);
                upgraded = true;
                badgeTier = tier;
            } else if (!cur.isEmpty() && score > Rows.i(cur.get(0), "Score")) {
                jdbc.update("UPDATE UserBadges SET Score = ? WHERE UserId = ? AND SkillId = ?", score, me.userId(), skillId);
            }
            if (isNew || upgraded) {
                jdbc.update("INSERT INTO Notifications (UserId, Message, Link) VALUES (?, ?, ?)", me.userId(),
                        In.cut("You earned a " + tierLabel(tier) + " badge in " + Rows.s(s, "Name") + "!", 500), "skills.html?skill=" + skillId);
            }
        }

        List<Map<String, Object>> breakdown = new ArrayList<>();
        for (int d = 1; d <= 3; d++) {
            if (total[d] == 0) continue;
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("level", d);
            m.put("label", DIFFICULTY[d]);
            m.put("correct", right[d]);
            m.put("total", total[d]);
            breakdown.add(m);
        }

        Map<String, Object> out = new LinkedHashMap<>();
        out.put("score", score);
        out.put("correctCount", ok);
        out.put("total", key.size());
        out.put("passed", tier != null);
        out.put("tier", tier);
        out.put("level", levelFor(score));
        out.put("newBadge", isNew);
        out.put("upgradedBadge", upgraded);
        out.put("badgeTier", tracked ? badgeTier : tier);
        out.put("tiers", tiers());
        out.put("breakdown", breakdown);
        out.put("correct", correct);
        out.put("explanations", explain);
        out.put("tracked", tracked);
        out.put("attemptsUsed", used);
        out.put("next", tracked ? view(s, load(me)).get("next") : null);
        return out;
    }
}
