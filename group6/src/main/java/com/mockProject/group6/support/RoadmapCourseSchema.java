package com.mockProject.group6.support;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.StatementCallback;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;

/**
 * Makes sure every skill roadmap has at least one published course in each stage (Beginner, Intermediate, Advanced).
 * If a stage is empty it runs db/roadmap-courses.sql (same file as database/roadmap-courses.sql), which only adds the
 * courses that do not exist yet, so nobody has to remember to run it by hand. Safe on every start: when all stages are
 * already covered it does nothing. If anything fails it only logs a warning and the app still starts.
 */
@Component
@Order(20)
public class RoadmapCourseSchema implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(RoadmapCourseSchema.class);
    private final JdbcTemplate jdbc;

    public RoadmapCourseSchema(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void run(ApplicationArguments args) {
        try {
            Integer gaps = jdbc.queryForObject(
                    "SELECT COUNT(*) FROM Categories g CROSS JOIN (VALUES ('Beginner'), ('Intermediate'), ('Advanced')) AS l(Lvl) "
                            + "WHERE NOT EXISTS (SELECT 1 FROM Courses c JOIN Users i ON i.UserId = c.InstructorId WHERE c.CategoryId = g.CategoryId AND c.CourseLevel = l.Lvl "
                            + "AND c.Status = 'PUBLISHED' AND c.IsPersonal = FALSE AND (i.IsAuthor = TRUE OR i.Role = 'ADMIN'))", Integer.class);
            if (gaps == null || gaps == 0) return;
            // db/roadmap-courses.sql is one PL/pgSQL DO block, so it runs as a single statement and is all-or-nothing
            String sql = new String(new ClassPathResource("db/roadmap-courses.sql").getInputStream().readAllBytes(), StandardCharsets.UTF_8);
            jdbc.execute((StatementCallback<Void>) st -> { // no JDBC escape processing: the code samples in the lessons contain { }
                st.setEscapeProcessing(false);
                st.execute(sql);
                return null;
            });
            log.info("Roadmap courses added: {} empty stage(s) were found and filled", gaps);
        } catch (Exception e) {
            log.warn("Could not add the roadmap courses (run database/roadmap-courses.sql by hand): {}", e.toString());
        }
    }
}
