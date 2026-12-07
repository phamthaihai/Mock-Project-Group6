package com.mockProject.group6.service;

import com.mockProject.group6.security.AuthUser;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.util.Map;
import java.util.concurrent.CompletableFuture;

/**
 * The thank-you email after a top-up, in the same look as the purchase email.
 * It is sent only once the top-up has committed, off the request thread, and a mail failure is only logged.
 */
@Service
public class TopUpMailService {

    private static final Logger log = LoggerFactory.getLogger(TopUpMailService.class);
    private static final Map<String, String> METHODS = Map.of("CARD", "Credit / debit card", "EWALLET", "E-wallet", "BANK", "Bank transfer");

    private final MailService mail;
    private final String baseUrl;

    public TopUpMailService(MailService mail, @Value("${skilltrail.base-url:http://localhost:8080}") String baseUrl) {
        this.mail = mail;
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    }

    public void sendAfterCommit(AuthUser me, String ref, double amount, double balance, String method) {
        Runnable send = () -> CompletableFuture.runAsync(() -> send(me, ref, amount, balance, method));
        if (TransactionSynchronizationManager.isSynchronizationActive())
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    send.run();
                }
            });
        else send.run();
    }

    void send(AuthUser me, String ref, double amount, double balance, String method) {
        if (me.email() == null || me.email().isBlank()) return;
        try {
            mail.sendHtml(me.email(), "Thank you! " + WalletService.fmt(amount) + " was added to your SkillTrail balance", html(me, ref, amount, balance, method), plain(me, ref, amount, balance),
                    "skilltrail-banner", new ClassPathResource("mail/skilltrail-banner.gif"));
        } catch (Exception e) {
            log.warn("Top-up {} saved but the thank-you email failed: {}", ref, e.toString());
        }
    }

    private static String h(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String firstName(String full) {
        String[] p = full.trim().split("\\s+");
        return p.length == 0 ? full : p[p.length - 1]; // Vietnamese names: the given name comes last
    }

    private String plain(AuthUser me, String ref, double amount, double balance) {
        return "Hi " + me.fullName() + ",\n\nThank you for topping up your SkillTrail balance!\n\nAmount added: " + WalletService.fmt(amount)
                + "\nNew balance: " + WalletService.fmt(balance) + "\nReference: " + ref + "\n\nUse it at checkout: " + baseUrl + "/courses.html\n\n- The SkillTrail team";
    }

    private String html(AuthUser me, String ref, double amount, double balance, String method) {
        String how = METHODS.getOrDefault(method, "");
        return """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
                <meta name="color-scheme" content="dark light"><meta name="supported-color-schemes" content="dark light">
                <title>Thanks for your top-up</title>
                <style>body{margin:0;padding:0;-webkit-text-size-adjust:100%;}a{color:#22d3ee;}@media (max-width:600px){.px{padding-left:22px!important;padding-right:22px!important;}.h1{font-size:25px!important;}}</style></head>
                <body style="margin:0;padding:0;font-family:'Poppins','Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
                <div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#0b1020;">{{AMOUNT}} was added to your balance. Thank you!</div>
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr><td align="center" style="padding:32px 12px;">
                  <table role="presentation" width="560" cellpadding="0" cellspacing="0" border="0" bgcolor="#131a3a" style="width:100%;max-width:560px;background:#131a3a;border:1px solid #262e5c;border-radius:22px;overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.45);">
                    <tr><td bgcolor="#1a1040" style="background:#1a1040;line-height:0;font-size:0;">
                      <img src="cid:skilltrail-banner" width="560" alt="SkillTrail - Learn. Practise. Grow." style="display:block;width:100%;max-width:560px;height:auto;border:0;color:#ffffff;font:700 24px 'Segoe UI',Arial,sans-serif;">
                    </td></tr>
                    <tr><td class="px" style="padding:34px 40px 6px 40px;">
                      <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:3px;text-transform:uppercase;">Top-up confirmed</div>
                      <h1 class="h1" style="margin:10px 0 6px 0;color:#ffffff;font-size:28px;line-height:1.25;font-weight:700;letter-spacing:-.3px;">Thank you for your <span style="color:#ff5fa2;">top-up</span>!</h1>
                      <p style="margin:0 0 14px 0;color:#8f98c8;font-size:14px;line-height:1.6;">Hi {{NAME}},</p>
                      <p style="margin:0;color:#dfe3ff;font-size:16px;line-height:1.65;">Your balance is topped up and ready to use. Pick a course and pay with your balance in one click at checkout.</p>
                    </td></tr>
                    <tr><td class="px" style="padding:22px 40px 6px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td width="4" bgcolor="#6d5dfc" style="width:4px;background:#6d5dfc;background-image:linear-gradient(180deg,#6d5dfc,#ff5fa2);border-radius:4px 0 0 4px;font-size:0;line-height:0;">&nbsp;</td>
                        <td bgcolor="#0e1330" style="background:#0e1330;border:1px solid #262e5c;border-left:0;border-radius:0 14px 14px 0;padding:16px 20px;">
                          <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;margin-bottom:10px;">Your top-up</div>
                          <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
                            <tr><td style="color:#8f98c8;font-size:13px;padding:3px 0;">Amount added</td><td align="right" style="color:#ffffff;font-size:15px;font-weight:700;">{{AMOUNT}}</td></tr>
                            <tr><td style="color:#8f98c8;font-size:13px;padding:3px 0;">New balance</td><td align="right" style="color:#ffffff;font-size:15px;font-weight:700;">{{BALANCE}}</td></tr>
                            {{HOW}}
                          </table>
                          <div style="color:#6f78a8;font-size:12px;margin-top:12px;border-top:1px solid #262e5c;padding-top:10px;">Reference &middot; {{REF}}</div>
                        </td>
                      </tr></table>
                    </td></tr>
                    <tr><td align="center" style="padding:28px 40px 38px 40px;">
                      <table role="presentation" cellpadding="0" cellspacing="0" border="0" align="center"><tr>
                        <td align="center" bgcolor="#6d5dfc" style="border-radius:999px;background:#6d5dfc;background-image:linear-gradient(135deg,#6d5dfc,#ff5fa2);box-shadow:0 10px 26px rgba(109,93,252,.45);">
                          <a href="{{BASE}}/courses.html" style="display:inline-block;padding:14px 34px;color:#ffffff;text-decoration:none;font-weight:700;font-size:15px;border-radius:999px;">Browse courses &nbsp;&#8594;</a>
                        </td>
                      </tr></table>
                    </td></tr>
                    <tr><td class="px" align="center" bgcolor="#0e1330" style="background:#0e1330;border-top:1px solid #262e5c;padding:22px 40px;">
                      <p style="margin:0;color:#7e87b5;font-size:12px;line-height:1.7;">You are receiving this email because you topped up your balance on SkillTrail.<br>Did not do this? Please tell us on our <a href="{{BASE}}/support.html" style="color:#22d3ee;text-decoration:none;font-weight:600;">Support page</a>.</p>
                      <p style="margin:12px 0 0 0;color:#586088;font-size:11px;">SkillTrail &middot; FPT University, Hoa Lac, Hanoi</p>
                    </td></tr>
                  </table>
                </td></tr></table></body></html>
                """.replace("{{HOW}}", how.isEmpty() ? "" : "<tr><td style=\"color:#8f98c8;font-size:13px;padding:3px 0;\">Paid with</td><td align=\"right\" style=\"color:#dfe3ff;font-size:13px;\">" + h(how) + "</td></tr>")
                .replace("{{AMOUNT}}", h(WalletService.fmt(amount))).replace("{{BALANCE}}", h(WalletService.fmt(balance)))
                .replace("{{NAME}}", h(firstName(me.fullName()))).replace("{{REF}}", h(ref)).replace("{{BASE}}", h(baseUrl));
    }
}
