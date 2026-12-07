package com.mockProject.group6.service;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.Set;
import java.util.concurrent.CopyOnWriteArraySet;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Real-time push for the sharing sessions page, using Server-Sent Events (plain HTTP, no extra library).
 * Every open browser holds one SseEmitter. When somebody books, cancels or an admin edits a slot, publish() sends a tiny "update"
 * message to all of them; each page then reloads the slot list, so every role sees its own view without reloading the page.
 * The message carries no personal data, so the stream is public. State lives in memory: with more than one app instance, switch to a
 * shared broker (Redis, Postgres LISTEN/NOTIFY).
 */
@Component
public class SharingHub {

    private final Set<SseEmitter> clients = new CopyOnWriteArraySet<>();
    private final ScheduledExecutorService beat = Executors.newSingleThreadScheduledExecutor(r -> {
        Thread t = new Thread(r, "sharing-heartbeat");
        t.setDaemon(true);
        return t;
    });

    @PostConstruct
    void start() {
        // a comment line every 20 s keeps proxies (Render) from closing an idle stream
        beat.scheduleAtFixedRate(this::ping, 20, 20, TimeUnit.SECONDS);
    }

    @PreDestroy
    void stop() {
        beat.shutdownNow();
    }

    /** A new browser connects. It gets "hello" at once, and everybody gets the new viewer count. */
    public SseEmitter subscribe() {
        SseEmitter em = new SseEmitter(30 * 60_000L); // the browser reconnects by itself when this ends
        clients.add(em);
        em.onCompletion(() -> drop(em));
        em.onTimeout(() -> drop(em));
        em.onError(e -> drop(em));
        try {
            em.send(SseEmitter.event().name("hello").data(online()));
        } catch (IOException | RuntimeException e) {
            clients.remove(em);
        }
        presence();
        return em;
    }

    /** Tell every browser that something changed (type: booking, cancel, slot, event). */
    public void publish(String type, int eventId) {
        broadcast("update", "{\"type\":\"" + type + "\",\"eventId\":" + eventId + "}");
    }

    private void drop(SseEmitter em) {
        if (clients.remove(em)) presence();
    }

    private void presence() {
        broadcast("presence", online());
    }

    private String online() {
        return "{\"online\":" + clients.size() + "}";
    }

    private void broadcast(String name, String json) {
        for (SseEmitter em : clients) {
            try {
                em.send(SseEmitter.event().name(name).data(json));
            } catch (IOException | RuntimeException e) {
                clients.remove(em); // a closed tab: forget it quietly
            }
        }
    }

    private void ping() {
        for (SseEmitter em : clients) {
            try {
                em.send(SseEmitter.event().comment("ping"));
            } catch (IOException | RuntimeException e) {
                clients.remove(em);
            }
        }
    }
}
