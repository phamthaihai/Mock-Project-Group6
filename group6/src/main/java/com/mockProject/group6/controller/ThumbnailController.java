package com.mockProject.group6.controller;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.Auth;
import com.mockProject.group6.support.Http;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Base64;
import java.util.Map;
import java.util.UUID;

/**
 * Thumbnail upload for courses. The browser shrinks the picture and sends it as a data URL;
 * the file is stored under skilltrail.upload-dir/thumbs and the returned path (/uploads/thumbs/xxx.jpg)
 * goes into the course's normal imageUrl field, so nothing else about courses changes.
 */
@RestController
@RequestMapping("/api")
public class ThumbnailController {

    private static final int MAX_BYTES = 3 * 1024 * 1024;

    private final Auth auth;
    private final Path dir;

    public ThumbnailController(Auth auth, @Value("${skilltrail.upload-dir:uploads}") String uploadDir) {
        this.auth = auth;
        this.dir = Path.of(uploadDir).toAbsolutePath().normalize().resolve("thumbs");
    }

    @PostMapping("/personal/thumbnail")
    public ResponseEntity<Object> upload(HttpServletRequest req, @RequestBody(required = false) Map<String, Object> body) {
        auth.require(req);
        Object raw = body == null ? null : body.get("dataUrl");
        if (!(raw instanceof String s) || !s.startsWith("data:image/") || s.indexOf(";base64,") < 0)
            throw new ApiException(400, "Choose an image file");
        byte[] bytes;
        try {
            bytes = Base64.getDecoder().decode(s.substring(s.indexOf(";base64,") + 8).trim());
        } catch (IllegalArgumentException e) {
            throw new ApiException(400, "That image could not be read");
        }
        if (bytes.length == 0 || bytes.length > MAX_BYTES) throw new ApiException(400, "The image is too large (3 MB max)");
        String ext = extension(bytes);
        if (ext == null) throw new ApiException(400, "Use a JPG, PNG, WEBP or GIF image");
        try {
            Files.createDirectories(dir);
            String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            Files.write(dir.resolve(name), bytes);
            return Http.ok(Map.of("url", "/uploads/thumbs/" + name));
        } catch (IOException e) {
            throw new ApiException(500, "Could not save the image");
        }
    }

    /** The file type from its first bytes (never from the client's claim), null when it is not a supported image. */
    private static String extension(byte[] b) {
        if (b.length > 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) return "jpg";
        if (b.length > 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') return "png";
        if (b.length > 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F' && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') return "webp";
        if (b.length > 6 && b[0] == 'G' && b[1] == 'I' && b[2] == 'F' && b[3] == '8') return "gif";
        return null;
    }
}
