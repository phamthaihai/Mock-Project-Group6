package com.mockProject.group6.support;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.Map;

public final class Db {

    private Db() {
    }

    /**
     * Runs an INSERT and returns the generated identity value.
     * PostgreSQL returns every column of the new row for RETURN_GENERATED_KEYS (not just the identity), so KeyHolder.getKey()
     * would fail with "multiple keys". The identity column is always the first column of our tables, so we take the first value.
     */
    public static int insert(JdbcTemplate jdbc, String sql, Object... args) {
        KeyHolder kh = new GeneratedKeyHolder();
        jdbc.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            for (int k = 0; k < args.length; k++) ps.setObject(k + 1, args[k]);
            return ps;
        }, kh);
        Map<String, Object> keys = kh.getKeys();
        Object key = keys == null || keys.isEmpty() ? null : keys.values().iterator().next();
        if (!(key instanceof Number)) throw new IllegalStateException("No generated key");
        return ((Number) key).intValue();
    }
}
