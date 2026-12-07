package com.mockProject.group6.service;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** The learner's balance: top it up with the (demo) payment page, then pay for courses with it. */
@Service
public class WalletService {

    public static final double MIN_TOPUP = 10_000;
    public static final double MAX_TOPUP = 20_000_000;
    private static final List<String> METHODS = List.of("CARD", "EWALLET", "BANK");

    private final JdbcTemplate jdbc;
    private final ActivityService act;
    private final TopUpMailService mail;

    public WalletService(JdbcTemplate jdbc, ActivityService act, TopUpMailService mail) {
        this.jdbc = jdbc;
        this.act = act;
        this.mail = mail;
    }

    private static void need(boolean ok, String message) {
        if (!ok) throw new ApiException(400, message);
    }

    public double balance(int userId) {
        List<Double> l = jdbc.queryForList("SELECT Balance FROM Users WHERE UserId = ?", Double.class, userId);
        return l.isEmpty() || l.get(0) == null ? 0 : l.get(0);
    }

    /** GET /wallet: the balance, the limits of one top-up and the latest 20 movements. */
    public Map<String, Object> view(AuthUser me) {
        List<Map<String, Object>> tx = new ArrayList<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT TxId, Type, Amount, BalanceAfter, PaymentMethod, Reference, Note, CreatedAt FROM WalletTransactions "
                + "WHERE UserId = ? ORDER BY TxId DESC LIMIT 20", me.userId())) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("txId", Rows.i(r, "TxId"));
            o.put("type", Rows.s(r, "Type"));
            o.put("amount", Rows.d(r, "Amount"));
            o.put("balanceAfter", Rows.d(r, "BalanceAfter"));
            o.put("paymentMethod", Rows.s(r, "PaymentMethod"));
            o.put("reference", Rows.s(r, "Reference"));
            o.put("note", Rows.sn(r, "Note"));
            o.put("createdAt", Rows.ts(r, "CreatedAt"));
            tx.add(o);
        }
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("balance", balance(me.userId()));
        out.put("minTopUp", MIN_TOPUP);
        out.put("maxTopUp", MAX_TOPUP);
        out.put("transactions", tx);
        return out;
    }

    /** GET /wallet/history: every payment of this learner (top-ups and course purchases, whatever the method), newest first, plus the totals. */
    public Map<String, Object> history(AuthUser me) {
        List<Map<String, Object>> items = new ArrayList<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT LogId, Action, Amount, PaymentMethod, CourseId, CourseTitle, Detail, CreatedAt FROM ActivityLogs "
                + "WHERE UserId = ? AND LogType = 'PAYMENT' AND Action IN ('TOPUP','PAID') ORDER BY LogId DESC LIMIT 500", me.userId())) {
            boolean top = "TOPUP".equals(Rows.s(r, "Action"));
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("id", ((Number) r.get("LogId")).longValue());
            o.put("type", top ? "TOPUP" : "PURCHASE");
            o.put("amount", Rows.d(r, "Amount"));
            o.put("paymentMethod", Rows.sn(r, "PaymentMethod"));
            o.put("courseId", Rows.in(r, "CourseId"));
            o.put("title", top ? "Balance top-up" : Rows.sn(r, "CourseTitle"));
            o.put("detail", Rows.sn(r, "Detail"));
            o.put("createdAt", Rows.ts(r, "CreatedAt"));
            items.add(o);
        }
        Map<String, Object> t = jdbc.queryForMap("SELECT COALESCE(SUM(CASE WHEN Action = 'TOPUP' THEN Amount END), 0) AS Up, COALESCE(SUM(CASE WHEN Action = 'PAID' THEN Amount END), 0) AS Spent "
                + "FROM ActivityLogs WHERE UserId = ? AND LogType = 'PAYMENT'", me.userId());
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("balance", balance(me.userId()));
        out.put("topUpTotal", Rows.d(t, "Up"));
        out.put("spentTotal", Rows.d(t, "Spent"));
        out.put("items", items);
        return out;
    }

    /** POST /wallet/topup {amount, paymentMethod}. Card details are never sent to the server (the payment page is a demo). */
    @Transactional
    public Map<String, Object> topUp(AuthUser me, Map<String, Object> b) {
        if (me.admin()) throw new ApiException(403, "Admins do not have a balance");
        Double amount = In.num(b, "amount");
        need(amount != null && amount == Math.rint(amount), "Enter a whole amount in VND");
        need(amount >= MIN_TOPUP, "The minimum top-up is " + fmt(MIN_TOPUP));
        need(amount <= MAX_TOPUP, "The maximum top-up is " + fmt(MAX_TOPUP) + " at a time");
        String method = In.str(b, "paymentMethod");
        need(method != null && METHODS.contains(method), "Choose a payment method");
        Double after = jdbc.queryForObject("UPDATE Users SET Balance = Balance + ? WHERE UserId = ? RETURNING Balance", Double.class, amount, me.userId());
        int id = com.mockProject.group6.support.Db.insert(jdbc, "INSERT INTO WalletTransactions (UserId, Type, Amount, BalanceAfter, PaymentMethod, Note) VALUES (?, 'TOPUP', ?, ?, ?, 'Top-up')",
                me.userId(), amount, after, method);
        String ref = "TU-" + String.format("%06d", id);
        jdbc.update("UPDATE WalletTransactions SET Reference = ? WHERE TxId = ?", ref, id);
        act.log("PAYMENT", "TOPUP", me.userId(), me.email(), null, null, amount, method, "Balance top-up " + ref, me.fullName());
        mail.sendAfterCommit(me, ref, amount, after, method);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("reference", ref);
        out.put("amount", amount);
        out.put("balance", after);
        out.put("paymentMethod", method);
        return out;
    }

    /** Fails with a clear message when the balance cannot cover the amount (checked again, atomically, by pay()). */
    public void ensure(int userId, double amount) {
        if (balance(userId) < amount) throw notEnough(balance(userId), amount);
    }

    /** Takes a purchase from the balance. Must run inside the purchase transaction, so a failure undoes the enrollment too. */
    public void pay(int userId, double amount, String note, String reference) {
        if (amount <= 0) return;
        Double after = null;
        List<Double> l = jdbc.queryForList("UPDATE Users SET Balance = Balance - ? WHERE UserId = ? AND Balance >= ? RETURNING Balance", Double.class, amount, userId, amount);
        if (!l.isEmpty()) after = l.get(0);
        if (after == null) throw notEnough(balance(userId), amount);
        jdbc.update("INSERT INTO WalletTransactions (UserId, Type, Amount, BalanceAfter, PaymentMethod, Reference, Note) VALUES (?, 'PURCHASE', ?, ?, 'WALLET', ?, ?)",
                userId, amount, after, reference, In.cut(note, 200));
    }

    private static ApiException notEnough(double have, double need) {
        return new ApiException(402, "Not enough balance: you have " + fmt(have) + " and need " + fmt(need) + ". Top up your balance first.");
    }

    static String fmt(double v) {
        return java.text.NumberFormat.getCurrencyInstance(java.util.Locale.forLanguageTag("vi-VN")).format(v);
    }
}
