package com.mockProject.group6.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailPreparationException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.Resource;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Service
public class MailService {

    private final JavaMailSender sender;
    private final String from;
    private final String baseUrl;
    private final String bannerUrl;

    public MailService(JavaMailSender sender,
                       @Value("${skilltrail.mail.from:${spring.mail.username:no-reply@skilltrail.local}}") String from,
                       @Value("${skilltrail.base-url:http://localhost:8080}") String baseUrl,
                       @Value("${skilltrail.mail.banner-url:}") String bannerUrl) {
        this.bannerUrl = bannerUrl == null ? "" : bannerUrl.trim();
        this.sender = sender;
        this.from = from;
        this.baseUrl = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    }

    /** Throws org.springframework.mail.MailException if the message could not be sent. */
    public void send(String to, String subject, String text) {
        SimpleMailMessage m = new SimpleMailMessage();
        m.setFrom(from);
        m.setTo(to);
        m.setSubject(subject);
        m.setText(text);
        sender.send(m);
    }

    /** A formatted (HTML) email with a plain-text fallback for mail apps that cannot show HTML. Throws MailException on failure. */
    public void sendHtml(String to, String subject, String html, String plainText) {
        sendHtml(to, subject, html, plainText, null, null);
    }

    /**
     * Same, plus one image embedded in the message (referenced in the HTML as src="cid:&lt;inlineId&gt;").
     * An embedded image is shown by Gmail/Outlook/Apple Mail without "load images" and works on localhost,
     * which a normal https link to the site could not. If the image file is missing the email is still sent.
     */
    public void sendHtml(String to, String subject, String html, String plainText, String inlineId, Resource inlineImage) {
        try {
            MimeMessage m = sender.createMimeMessage();
            MimeMessageHelper h = new MimeMessageHelper(m, true, "UTF-8");
            h.setFrom(from);
            h.setTo(to);
            h.setSubject(subject);
            // Some mail relays (Mailjet, behind Render's blocked SMTP ports) drop embedded cid: images, which leaves a broken banner.
            // If SKILLTRAIL_MAIL_BANNER_URL is set, the banner is loaded from that public https address instead and nothing is embedded.
            boolean hosted = inlineId != null && !bannerUrl.isEmpty();
            h.setText(plainText, hosted ? html.replace("cid:" + inlineId, bannerUrl) : html);   // must come before addInline
            if (!hosted && inlineId != null && inlineImage != null && inlineImage.exists()) {
                h.addInline(inlineId, inlineImage, "image/gif");
            }
            sender.send(m);
        } catch (MessagingException e) {
            throw new MailPreparationException(e);
        }
    }

    /** The sign-up code email: same look as the purchase and top-up emails (banner, dark card, big code). */
    public void sendVerificationCode(String to, String code) {
        sendCode(to, "SkillTrail verification code", "Verify your email", "Confirm your <span style=\"color:#ff5fa2;\">email</span>",
                "Welcome to SkillTrail! Enter this code on the sign-up page to finish creating your account.",
                code, "If you did not sign up for SkillTrail, you can safely ignore this email.");
    }

    /** The forgot-password code email, same design. */
    public void sendResetCode(String to, String code) {
        sendCode(to, "SkillTrail password reset code", "Password reset", "Reset your <span style=\"color:#ff5fa2;\">password</span>",
                "We received a request to reset your SkillTrail password. Enter this code on the reset page to choose a new one.",
                code, "If you did not ask for this, you can ignore this email. Your password will not change.");
    }

    private void sendCode(String to, String subject, String kicker, String headline, String intro, String code, String footnote) {
        String plain = intro + "\n\nYour code: " + code + "\nIt expires in 10 minutes.\n\n" + footnote + "\n\n- The SkillTrail team";
        String html = """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
                <meta name="color-scheme" content="dark light"><meta name="supported-color-schemes" content="dark light">
                <title>{{SUBJECT}}</title>
                <style>body{margin:0;padding:0;-webkit-text-size-adjust:100%;}a{color:#22d3ee;}@media (max-width:600px){.px{padding-left:22px!important;padding-right:22px!important;}.h1{font-size:25px!important;}.code{font-size:32px!important;letter-spacing:4px!important;}}</style></head>
                <body style="margin:0;padding:0;font-family:'Poppins','Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
                <div style="display:none;max-height:0;overflow:hidden;opacity:0;color:#0b1020;">Your SkillTrail code is {{CODE}}. It expires in 10 minutes.</div>
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr><td align="center" style="padding:32px 12px;">
                  <table role="presentation" width="560" cellpadding="0" cellspacing="0" border="0" bgcolor="#131a3a" style="width:100%;max-width:560px;background:#131a3a;border:1px solid #262e5c;border-radius:22px;overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.45);">
                    <tr><td bgcolor="#1a1040" style="background:#1a1040;line-height:0;font-size:0;">
                      <img src="cid:skilltrail-banner" width="560" alt="SkillTrail - Learn. Practise. Grow." style="display:block;width:100%;max-width:560px;height:auto;border:0;color:#ffffff;font:700 24px 'Segoe UI',Arial,sans-serif;">
                    </td></tr>
                    <tr><td class="px" style="padding:34px 40px 6px 40px;">
                      <div style="color:#22d3ee;font-size:11px;font-weight:700;letter-spacing:3px;text-transform:uppercase;">{{KICKER}}</div>
                      <h1 class="h1" style="margin:10px 0 10px 0;color:#ffffff;font-size:28px;line-height:1.25;font-weight:700;letter-spacing:-.3px;">{{HEADLINE}}</h1>
                      <p style="margin:0;color:#dfe3ff;font-size:16px;line-height:1.65;">{{INTRO}}</p>
                    </td></tr>
                    <tr><td class="px" align="center" style="padding:24px 40px 6px 40px;">
                      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"><tr>
                        <td align="center" bgcolor="#0e1330" style="background:#0e1330;border:1px solid #262e5c;border-radius:16px;padding:22px 12px;">
                          <div style="color:#8f98c8;font-size:11px;font-weight:700;letter-spacing:1.5px;text-transform:uppercase;margin-bottom:8px;">Your code</div>
                          <div class="code" style="color:#ffffff;font-size:40px;font-weight:800;letter-spacing:6px;font-family:'Poppins','Segoe UI',Roboto,Arial,sans-serif;">{{SPACED}}</div>
                          <div style="color:#6f78a8;font-size:12px;margin-top:10px;">Expires in 10 minutes</div>
                        </td>
                      </tr></table>
                    </td></tr>
                    <tr><td class="px" style="padding:22px 40px 34px 40px;">
                      <p style="margin:0;color:#8f98c8;font-size:13px;line-height:1.6;">{{FOOTNOTE}}</p>
                    </td></tr>
                    <tr><td class="px" align="center" bgcolor="#0e1330" style="background:#0e1330;border-top:1px solid #262e5c;padding:22px 40px;">
                      <p style="margin:0;color:#7e87b5;font-size:12px;line-height:1.7;">Never share this code with anyone. SkillTrail will never ask for it.<br>Need help? Visit our <a href="{{BASE}}/support.html" style="color:#22d3ee;text-decoration:none;font-weight:600;">Support page</a>.</p>
                      <p style="margin:12px 0 0 0;color:#586088;font-size:11px;">SkillTrail &middot; FPT University, Hoa Lac, Hanoi</p>
                    </td></tr>
                  </table>
                </td></tr></table></body></html>
                """.replace("{{SUBJECT}}", subject).replace("{{KICKER}}", kicker).replace("{{HEADLINE}}", headline).replace("{{INTRO}}", intro)
                .replace("{{CODE}}", code).replace("{{SPACED}}", code).replace("{{FOOTNOTE}}", footnote).replace("{{BASE}}", baseUrl);
        sendHtml(to, subject, html, plain, "skilltrail-banner", new ClassPathResource("mail/skilltrail-banner.gif"));
    }
}
