package com.mockProject.group6.controller;

import com.mockProject.group6.exception.ApiException;
import com.mockProject.group6.security.Auth;
import com.mockProject.group6.support.Http;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.UUID;

/**
 * Lesson video upload: POST /api/videos (multipart field "file"). The file is stored under skilltrail.upload-dir/videos
 * and the returned path (/uploads/videos/xxx.mp4) goes into the lesson's normal contentUrl field.
 * UploadsConfig already serves /uploads/** and Spring answers HTTP Range requests for those files, so seeking in the player works.
 * The file type is read from the first bytes, never from the name or content type the browser claims.
 */
@RestController
@RequestMapping("/api")
public class VideoController {

    private final Auth auth;
    private final Path dir;

    public VideoController(Auth auth, @Value("${skilltrail.upload-dir:uploads}") String uploadDir) {
        this.auth = auth;
        this.dir = Path.of(uploadDir).toAbsolutePath().normalize().resolve("videos");
    }

    @PostMapping("/videos")
    public ResponseEntity<Object> upload(HttpServletRequest req, @RequestParam(value = "file", required = false) MultipartFile file) {
        auth.require(req); // admins (course lessons) and students (personal courses)
        if (file == null || file.isEmpty()) throw new ApiException(400, "Choose a video file");
        try (InputStream in = file.getInputStream()) {
            byte[] head = in.readNBytes(16);
            String ext = extension(head);
            if (ext == null) throw new ApiException(400, "Use an MP4, WebM or OGG video");
            Files.createDirectories(dir);
            String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            Path target = dir.resolve(name);
            Files.write(target, head);
            try (var out = Files.newOutputStream(target, java.nio.file.StandardOpenOption.APPEND)) {
                in.transferTo(out);
            }
            return Http.ok(Map.of("url", "/uploads/videos/" + name, "size", file.getSize()));
        } catch (IOException e) {
            throw new ApiException(500, "Could not save the video");
        }
    }

    /** mp4 / mov / m4v ("ftyp" box), webm / mkv (EBML header) or ogg ("OggS"); null for anything else. */
    private static String extension(byte[] b) {
        if (b.length >= 12 && b[4] == 'f' && b[5] == 't' && b[6] == 'y' && b[7] == 'p') return "mp4";
        if (b.length >= 4 && (b[0] & 0xFF) == 0x1A && (b[1] & 0xFF) == 0x45 && (b[2] & 0xFF) == 0xDF && (b[3] & 0xFF) == 0xA3) return "webm";
        if (b.length >= 4 && b[0] == 'O' && b[1] == 'g' && b[2] == 'g' && b[3] == 'S') return "ogg";
        return null;
    }
}
