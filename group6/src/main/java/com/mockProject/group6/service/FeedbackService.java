package com.mockProject.group6.service;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.AuthUser;
import com.mockProject.group6.support.Db;
import com.mockProject.group6.support.In;
import com.mockProject.group6.support.Rows;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** The feedback form: saves the message and emails the sender a formatted thank-you. */
@Service
public class FeedbackService {

    private static final Logger log = LoggerFactory.getLogger(FeedbackService.class);
    static final String PROMISE = "We value your feedback and will get back to you soon!";
    private static final String BANNER_ID = "skilltrail-banner"; // the cid: used in the email HTML

    private final JdbcTemplate jdbc;
    private final MailService mail;
    private final ActivityService act;
    private final String baseUrl;

    public FeedbackService(JdbcTemplate jdbc, MailService mail, ActivityService act,
                           @Value("${skilltrail.base-url:http://localhost:8080}") String baseUrl) {
        this.jdbc = jdbc;
        this.mail = mail;
        this.act = act;
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    }

    /** POST /feedback {name, email, message}. The message is always saved; emailSent tells whether the thank-you went out. */
    public Map<String, Object> submit(AuthUser me, Map<String, Object> b) {
        String name = In.trim(b, "name"), email = In.trim(b, "email"), message = In.trim(b, "message");
        if (name.isEmpty()) throw new ApiException(400, "Name is required");
        if (!email.matches("^\\S+@\\S+\\.\\S+$") || email.length() > 150) throw new ApiException(400, "Enter a valid email");
        if (message.length() < 10) throw new ApiException(400, "Message must be at least 10 characters");
        name = In.cut(name, 100);
        message = In.cut(message, 2000);

        int id = Db.insert(jdbc, "INSERT INTO Feedback (UserId, Name, Email, Message) VALUES (?, ?, ?, ?)",
                me == null ? null : me.userId(), name, email, message);
        act.notifyAdmins("New feedback from " + name, "admin.html");

        boolean sent = false;
        try {
            mail.sendHtml(email, "Thanks for your feedback, " + firstName(name) + "!", html(id, name, message), plain(id, name),
                    BANNER_ID, new ClassPathResource("mail/skilltrail-banner.gif"));
            sent = true;
            jdbc.update("UPDATE Feedback SET EmailSent = TRUE WHERE FeedbackId = ?", id);
        } catch (RuntimeException e) { // the feedback is already saved; do not lose it because SMTP is down
            log.warn("Feedback {} saved but the thank-you email failed: {}", id, e.toString());
        }
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("feedbackId", id);
        out.put("emailSent", sent);
        return out;
    }

    /** GET /admin/feedback: latest 500 */
    public List<Map<String, Object>> list() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> f : jdbc.queryForList("SELECT FeedbackId, UserId, Name, Email, Message, EmailSent, CreatedAt FROM Feedback ORDER BY CreatedAt DESC, FeedbackId DESC LIMIT 500")) {
            Map<String, Object> o = new LinkedHashMap<>();
            o.put("feedbackId", Rows.i(f, "FeedbackId"));
            o.put("userId", Rows.in(f, "UserId"));
            o.put("name", Rows.s(f, "Name"));
            o.put("email", Rows.s(f, "Email"));
            o.put("message", Rows.s(f, "Message"));
            o.put("emailSent", Rows.b(f, "EmailSent"));
            o.put("createdAt", Rows.ts(f, "CreatedAt"));
            out.add(o);
        }
        return out;
    }

    /* ------------------------------------------------------------------ the email */

    private static String firstName(String full) {
        String[] p = full.trim().split("\\s+");
        return p.length == 0 ? full : p[p.length - 1]; // Vietnamese names: the given name comes last
    }

    private static String h(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String plain(int id, String name) {
        return "Hi " + name + ",\n\nThank you for taking the time to write to us.\n" + PROMISE
                + "\n\nReference: FB-" + id + "\n\n- The SkillTrail team";
    }

    /**
     * Table layout with inline CSS (the only thing every mail app renders the same way), styled like the website:
     * dark navy, violet-to-pink gradient, cyan accent. The header is an animated GIF embedded in the message (cid:skilltrail-banner).
     * Gmail does not run CSS animation, so the movement lives in the GIF; everything else is static and safe in every client.
     */
    private String html(int id, String name, String message) {
        return """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="UTF-8">
                <meta name="viewport" content="width=device-width,initial-scale=1">
                <meta name="color-scheme" content="dark light"><meta name="supported-color-schemes" content="dark light">
                <title>Thanks for your feedback</title>
                <style>
                  body{margin:0;padding:0;-webkit-text-size-adjust:100%;}
                  a{color:#22d3ee;}
                  @media (max-width:600px){
                    .px{padding-left:22px!important;padding-right:22px!important;}
                    .h1{font-size:25px!important;}
                  }
                </style></head>
                <body style="margin:0;padding:0;font-family:'Poppins','Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
                <div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#0b1020;">{{PROMISE}}</div>
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                <tr><td align="center" style="padding:32px 12px;">
                  <table role="presentation" width="560" cellpadding="0" cellspacing="0" border="0" bgcolor="#131a3a" style="width:100%;max-width:560px;background:#131a3a;border:1px solid #262e5c;border-radius:22px;overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.45);">

                    <tr><td bgcolor="#1a1040" style="background:#1a1040;line-height:0;font-size:0;">
                      <img src="cid:skilltrail-banner" width="560" alt="SkillTrail - Learn. Practise. Grow." style="display:block;width:100%;max-width:560px;height:auto;border:0;color:#ffffff;font:700 24px 'Segoe UI',Arial,sans-serif;">
                    </td></tr>

                    <tr><td class="px" style="padding:34px 40px 6px 40px;">
                      <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:3px;text-transform:uppercase;">Feedback received</div>
                      <h1 class="h1" style="margin:10px 0 6px 0;color:#ffffff;font-size:28px;line-height:1.25;font-weight:700;letter-spacing:-.3px;">Thank you for your <span style="color:#ff5fa2;">feedback</span>!</h1>
                      <p style="margin:0 0 14px 0;color:#8f98c8;font-size:14px;line-height:1.6;">Hi {{NAME}},</p>
                      <p style="margin:0;color:#dfe3ff;font-size:16px;line-height:1.65;">{{PROMISE}}</p>
                    </td></tr>

                    <tr><td class="px" style="padding:22px 40px 6px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td width="4" bgcolor="#6d5dfc" style="width:4px;background:#6d5dfc;background-image:linear-gradient(180deg,#6d5dfc,#ff5fa2);border-radius:4px 0 0 4px;font-size:0;line-height:0;">&nbsp;</td>
                        <td bgcolor="#0e1330" style="background:#0e1330;border:1px solid #262e5c;border-left:0;border-radius:0 14px 14px 0;padding:16px 20px;">
                          <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;margin-bottom:8px;">What you sent us</div>
                          <div style="color:#dfe3ff;font-size:14px;line-height:1.65;white-space:pre-wrap;word-break:break-word;">{{MESSAGE}}</div>
                          <div style="color:#6f78a8;font-size:12px;margin-top:12px;">Reference &middot; FB-{{ID}}</div>
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td class="px" style="padding:26px 40px 4px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="30" height="30" align="center" valign="middle" bgcolor="#6d5dfc" style="width:30px;height:30px;border-radius:15px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);color:#ffffff;font-size:14px;font-weight:700;line-height:30px;">&#10003;</td></tr></table>
                          <div style="color:#ffffff;font-size:12px;font-weight:600;margin-top:8px;">Received</div>
                        </td>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="26" height="26" align="center" valign="middle" style="width:26px;height:26px;border-radius:15px;border:2px solid #3a437a;color:#8f98c8;font-size:13px;font-weight:700;line-height:26px;">2</td></tr></table>
                          <div style="color:#8f98c8;font-size:12px;font-weight:600;margin-top:8px;">Our team reads it</div>
                        </td>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="26" height="26" align="center" valign="middle" style="width:26px;height:26px;border-radius:15px;border:2px solid #3a437a;color:#8f98c8;font-size:13px;font-weight:700;line-height:26px;">3</td></tr></table>
                          <div style="color:#8f98c8;font-size:12px;font-weight:600;margin-top:8px;">We get back to you</div>
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td align="center" style="padding:28px 40px 38px 40px;">
                      <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr>
                        <td align="center" bgcolor="#6d5dfc" style="border-radius:999px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);box-shadow:0 10px 26px rgba(109,93,252,.45);">
                          <a href="{{BASE}}/courses.html" style="display:inline-block;padding:14px 34px;color:#ffffff;text-decoration:none;font-weight:700;font-size:15px;border-radius:999px;">Keep exploring courses &nbsp;&#8594;</a>
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td class="px" align="center" bgcolor="#0e1330" style="background:#0e1330;border-top:1px solid #262e5c;padding:22px 40px;">
                      <p style="margin:0;color:#7e87b5;font-size:12px;line-height:1.7;">You are receiving this email because you sent feedback on SkillTrail.<br>Need help sooner? Visit our <a href="{{BASE}}/support.html" style="color:#22d3ee;text-decoration:none;font-weight:600;">Support page</a>.</p>
                      <p style="margin:12px 0 0 0;color:#586088;font-size:11px;">SkillTrail &middot; FPT University, Hoa Lac, Hanoi</p>
                    </td></tr>
                  </table>
                </td></tr></table>
                </body></html>
                """.replace("{{NAME}}", h(name)).replace("{{PROMISE}}", h(PROMISE)).replace("{{MESSAGE}}", h(message))
                .replace("{{ID}}", String.valueOf(id)).replace("{{BASE}}", h(baseUrl));
    }
}
