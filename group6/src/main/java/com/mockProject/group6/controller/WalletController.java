package com.mockProject.group6.controller;

import com.mockProject.group6.security.Auth;
import com.mockProject.group6.service.WalletService;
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

/** The learner's balance: GET /api/wallet and POST /api/wallet/topup. */
@RestController
@RequestMapping("/api/wallet")
public class WalletController {

    private final Auth auth;
    private final WalletService wallet;

    public WalletController(Auth auth, WalletService wallet) {
        this.auth = auth;
        this.wallet = wallet;
    }

    @GetMapping
    public ResponseEntity<Object> view(HttpServletRequest req) {
        return Http.ok(wallet.view(auth.student(req)));
    }

    @GetMapping("/history")
    public ResponseEntity<Object> history(HttpServletRequest req) {
        return Http.ok(wallet.history(auth.student(req)));
    }

    @PostMapping("/topup")
    public ResponseEntity<Object> topUp(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        return Http.ok(wallet.topUp(auth.student(req), In.body(body)));
    }
}
