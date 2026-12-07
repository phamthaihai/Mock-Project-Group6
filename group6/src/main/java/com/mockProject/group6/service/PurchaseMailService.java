package com.mockProject.group6.service;

import com.mockProject.group6.security.AuthUser;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import java.text.NumberFormat;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * The thank-you email after a purchase: same look as the feedback email (dark navy card, animated SkillTrail banner,
 * violet-to-pink button), with a "Study now" button that opens the course straight in the lesson player.
 * Sending never breaks a checkout: a mail failure is only logged.
 */
@Service
public class PurchaseMailService {

    private static final Logger log = LoggerFactory.getLogger(PurchaseMailService.class);
    private static final String BANNER_ID = "skilltrail-banner";
    private static final Map<String, String> METHODS = Map.of("CARD", "Credit / debit card", "EWALLET", "E-wallet", "BANK", "Bank transfer", "DEMO", "Demo payment", "WALLET", "SkillTrail balance");

    private final MailService mail;
    private final String baseUrl;

    public PurchaseMailService(MailService mail, @Value("${skilltrail.base-url:http://localhost:8080}") String baseUrl) {
        this.mail = mail;
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    }

    /** items: maps with courseId, title and price. Safe to call from any thread. */
    public void send(AuthUser me, List<Map<String, Object>> items, String orderNumber, double total, String method) {
        if (items.isEmpty() || me.email() == null || me.email().isBlank()) return;
        try {
            String subject = items.size() == 1 ? "You're in! Start \"" + items.get(0).get("title") + "\" now" : "Thanks for your purchase, " + firstName(me.fullName()) + "!";
            mail.sendHtml(me.email(), subject, html(me, items, orderNumber, total, method), plain(me, items, orderNumber),
                    BANNER_ID, new ClassPathResource("mail/skilltrail-banner.gif"));
        } catch (Exception e) {
            log.warn("Purchase {} saved but the thank-you email failed: {}", orderNumber, e.toString());
        }
    }

    private static String firstName(String full) {
        String[] p = full.trim().split("\\s+");
        return p.length == 0 ? full : p[p.length - 1]; // Vietnamese names: the given name comes last
    }

    private static String h(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String price(double v) {
        return v > 0 ? NumberFormat.getCurrencyInstance(Locale.forLanguageTag("vi-VN")).format(v) : "Free";
    }

    private static int id(Map<String, Object> i) {
        return ((Number) i.get("courseId")).intValue();
    }

    private static double cost(Map<String, Object> i) {
        Object p = i.get("price");
        return p instanceof Number ? ((Number) p).doubleValue() : 0;
    }

    private String plain(AuthUser me, List<Map<String, Object>> items, String order) {
        StringBuilder sb = new StringBuilder("Hi " + me.fullName() + ",\n\nThank you for your purchase! You can start learning right away.\n\n");
        for (Map<String, Object> i : items) sb.append("- ").append(i.get("title")).append(": ").append(baseUrl).append("/learn.html?id=").append(id(i)).append('\n');
        return sb.append("\nOrder: ").append(order).append("\n\n- The SkillTrail team").toString();
    }

    private String html(AuthUser me, List<Map<String, Object>> items, String order, double total, String method) {
        boolean one = items.size() == 1;
        StringBuilder rows = new StringBuilder();
        for (int k = 0; k < items.size(); k++) {
            Map<String, Object> i = items.get(k);
            String study = one ? "" : """
                    <td align="right" valign="middle" style="padding-left:12px;white-space:nowrap;"><a href="{{BASE}}/learn.html?id=%d" style="display:inline-block;padding:7px 16px;border-radius:999px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);color:#ffffff;text-decoration:none;font-weight:700;font-size:12px;">Study now</a></td>""".formatted(id(i));
            rows.append("""
                    <tr><td style="padding:%dpx 0 0 0;"><table role="presentation" width="100%%" cellpadding="0" cellspacing="0" border="0"><tr>
                      <td valign="middle"><div style="color:#ffffff;font-size:14px;font-weight:600;line-height:1.4;">%s</div><div style="color:#8f98c8;font-size:12px;margin-top:2px;">%s</div></td>%s
                    </tr></table></td></tr>""".formatted(k == 0 ? 0 : 12, h(String.valueOf(i.get("title"))), price(cost(i)), study));
        }
        String button = one
                ? "<a href=\"{{BASE}}/learn.html?id=" + id(items.get(0)) + "\" style=\"display:inline-block;padding:14px 34px;color:#ffffff;text-decoration:none;font-weight:700;font-size:15px;border-radius:999px;\">Study now &nbsp;&#8594;</a>"
                : "<a href=\"{{BASE}}/my-courses.html\" style=\"display:inline-block;padding:14px 34px;color:#ffffff;text-decoration:none;font-weight:700;font-size:15px;border-radius:999px;\">Go to my courses &nbsp;&#8594;</a>";
        String lead = one ? "Your course is ready. Jump straight in and start learning whenever you like!"
                : "Your " + items.size() + " courses are ready. Jump straight in and start learning whenever you like!";
        String paid = total > 0 ? "<div style=\"color:#dfe3ff;font-size:13px;margin-top:14px;border-top:1px solid #262e5c;padding-top:12px;\">Total paid &middot; <b style=\"color:#ffffff;\">" + h(price(total)) + "</b>"
                + (method != null && METHODS.containsKey(method) ? " <span style=\"color:#8f98c8;\">(" + h(METHODS.get(method)) + ")</span>" : "") + "</div>" : "";
        return """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="UTF-8">
                <meta name="viewport" content="width=device-width,initial-scale=1">
                <meta name="color-scheme" content="dark light"><meta name="supported-color-schemes" content="dark light">
                <title>Thanks for your purchase</title>
                <style>
                  body{margin:0;padding:0;-webkit-text-size-adjust:100%;}
                  a{color:#22d3ee;}
                  @media (max-width:600px){
                    .px{padding-left:22px!important;padding-right:22px!important;}
                    .h1{font-size:25px!important;}
                  }
                </style></head>
                <body style="margin:0;padding:0;font-family:'Poppins','Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
                <div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#0b1020;">{{LEAD}}</div>
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                <tr><td align="center" style="padding:32px 12px;">
                  <table role="presentation" width="560" cellpadding="0" cellspacing="0" border="0" bgcolor="#131a3a" style="width:100%;max-width:560px;background:#131a3a;border:1px solid #262e5c;border-radius:22px;overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.45);">

                    <tr><td bgcolor="#1a1040" style="background:#1a1040;line-height:0;font-size:0;">
                      <img src="cid:skilltrail-banner" width="560" alt="SkillTrail - Learn. Practise. Grow." style="display:block;width:100%;max-width:560px;height:auto;border:0;color:#ffffff;font:700 24px 'Segoe UI',Arial,sans-serif;">
                    </td></tr>

                    <tr><td class="px" style="padding:34px 40px 6px 40px;">
                      <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:3px;text-transform:uppercase;">Purchase confirmed</div>
                      <h1 class="h1" style="margin:10px 0 6px 0;color:#ffffff;font-size:28px;line-height:1.25;font-weight:700;letter-spacing:-.3px;">Thank you for your <span style="color:#ff5fa2;">purchase</span>!</h1>
                      <p style="margin:0 0 14px 0;color:#8f98c8;font-size:14px;line-height:1.6;">Hi {{NAME}},</p>
                      <p style="margin:0;color:#dfe3ff;font-size:16px;line-height:1.65;">{{LEAD}}</p>
                    </td></tr>

                    <tr><td class="px" style="padding:22px 40px 6px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td width="4" bgcolor="#6d5dfc" style="width:4px;background:#6d5dfc;background-image:linear-gradient(180deg,#6d5dfc,#ff5fa2);border-radius:4px 0 0 4px;font-size:0;line-height:0;">&nbsp;</td>
                        <td bgcolor="#0e1330" style="background:#0e1330;border:1px solid #262e5c;border-left:0;border-radius:0 14px 14px 0;padding:16px 20px;">
                          <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;margin-bottom:10px;">{{HEADING}}</div>
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">{{ROWS}}</table>
                          {{PAID}}
                          <div style="color:#6f78a8;font-size:12px;margin-top:12px;">Order &middot; {{ORDER}}</div>
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td class="px" style="padding:26px 40px 4px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="30" height="30" align="center" valign="middle" bgcolor="#6d5dfc" style="width:30px;height:30px;border-radius:15px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);color:#ffffff;font-size:14px;font-weight:700;line-height:30px;">&#10003;</td></tr></table>
                          <div style="color:#ffffff;font-size:12px;font-weight:600;margin-top:8px;">Purchased</div>
                        </td>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="26" height="26" align="center" valign="middle" style="width:26px;height:26px;border-radius:15px;border:2px solid #3a437a;color:#8f98c8;font-size:13px;font-weight:700;line-height:26px;">2</td></tr></table>
                          <div style="color:#8f98c8;font-size:12px;font-weight:600;margin-top:8px;">Start learning</div>
                        </td>
                        <td class="step" width="33%" align="center" valign="top" style="padding:0 4px;">
                          <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr><td width="26" height="26" align="center" valign="middle" style="width:26px;height:26px;border-radius:15px;border:2px solid #3a437a;color:#8f98c8;font-size:13px;font-weight:700;line-height:26px;">3</td></tr></table>
                          <div style="color:#8f98c8;font-size:12px;font-weight:600;margin-top:8px;">Earn your certificate</div>
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td align="center" style="padding:28px 40px 38px 40px;">
                      <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr>
                        <td align="center" bgcolor="#6d5dfc" style="border-radius:999px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);box-shadow:0 10px 26px rgba(109,93,252,.45);">
                          {{BUTTON}}
                        </td>
                      </tr></table>
                    </td></tr>

                    <tr><td class="px" align="center" bgcolor="#0e1330" style="background:#0e1330;border-top:1px solid #262e5c;padding:22px 40px;">
                      <p style="margin:0;color:#7e87b5;font-size:12px;line-height:1.7;">You are receiving this email because you bought a course on SkillTrail.<br>Need help sooner? Visit our <a href="{{BASE}}/support.html" style="color:#22d3ee;text-decoration:none;font-weight:600;">Support page</a>.</p>
                      <p style="margin:12px 0 0 0;color:#586088;font-size:11px;">SkillTrail &middot; FPT University, Hoa Lac, Hanoi</p>
                    </td></tr>
                  </table>
                </td></tr></table>
                </body></html>
                """.replace("{{BUTTON}}", button).replace("{{ROWS}}", rows).replace("{{PAID}}", paid)
                .replace("{{HEADING}}", one ? "Your course" : "Your courses").replace("{{LEAD}}", h(lead))
                .replace("{{NAME}}", h(me.fullName())).replace("{{ORDER}}", h(order)).replace("{{BASE}}", h(baseUrl));
    }
}
