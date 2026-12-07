package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.ChatService;
import com.mockProject.group6.support.ClientInfo;
import com.mockProject.group6.support.Http;
import com.mockProject.group6.support.In;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/** The SkillTrail chatbot (public: guests can ask too) and the admin list of questions. */
@RestController
@RequestMapping("/api")
public class ChatController {

    private final Auth auth;
    private final ChatService chat;

    public ChatController(Auth auth, ChatService chat) {
        this.auth = auth;
        this.chat = chat;
    }

    @PostMapping("/chat")
    public ResponseEntity<Object> ask(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        return Http.ok(chat.reply(auth.current(req), ClientInfo.ip(req), In.body(body)));
    }

    @GetMapping("/admin/chat-logs")
    public ResponseEntity<Object> logs(HttpServletRequest req) {
        auth.admin(req);
        return Http.ok(chat.logs());
    }
}
