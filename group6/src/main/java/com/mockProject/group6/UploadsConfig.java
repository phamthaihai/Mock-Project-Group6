package com.mockProject.group6;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.nio.file.Path;
import java.util.concurrent.TimeUnit;

/** Serves uploaded course thumbnails (skilltrail.upload-dir, default ./uploads) at /uploads/**. */
@Configuration
public class UploadsConfig implements WebMvcConfigurer {

    private final String uploadDir;

    public UploadsConfig(@Value("${skilltrail.upload-dir:uploads}") String uploadDir) {
        this.uploadDir = uploadDir;
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = Path.of(uploadDir).toAbsolutePath().normalize().toUri().toString();
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations(location.endsWith("/") ? location : location + "/")
                .setCacheControl(org.springframework.http.CacheControl.maxAge(30, TimeUnit.DAYS).cachePublic());
    }
}
