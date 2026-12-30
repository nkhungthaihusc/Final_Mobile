package com.flutter.bookstore.config;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Enumeration;
import java.util.List;

import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.util.ContentCachingRequestWrapper;
import org.springframework.web.util.ContentCachingResponseWrapper;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class ApiLoggingFilter extends OncePerRequestFilter {

    private static final int BOX_WIDTH = 68;
    private static final int CACHE_LIMIT = 1024 * 1024;

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return !request.getRequestURI().startsWith("/api/");
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain) throws ServletException, IOException {

        ContentCachingRequestWrapper req = new ContentCachingRequestWrapper(request, CACHE_LIMIT);
        ContentCachingResponseWrapper res = new ContentCachingResponseWrapper(response);

        long start = System.currentTimeMillis();
        Exception thrown = null;
        try {
            filterChain.doFilter(req, res);
        } catch (Exception ex) {
            thrown = ex;
            throw ex;
        } finally {
            long durationMs = System.currentTimeMillis() - start;
            logRequest(req);
            logResponse(req, res, durationMs, thrown);
            res.copyBodyToResponse();
        }
    }

    private void logRequest(ContentCachingRequestWrapper req) {
        List<List<String>> sections = new ArrayList<>();

        String url = fullUrl(req);
        sections.add(List.of(
                "Method : " + req.getMethod(),
                "URL    : " + url,
                "Client : " + req.getRemoteAddr()));

        List<String> headers = readHeaders(req.getHeaderNames(), req::getHeader);
        if (!headers.isEmpty()) {
            sections.add(headers);
        }

        String body = isLoggable(req.getContentType()) ? decode(req.getContentAsByteArray()) : "(binary)";
        if (!body.isEmpty()) {
            sections.add(formatBody(body));
        }

        log.info("\n{}", buildBox("REQUEST", sections));
    }

    private void logResponse(
            ContentCachingRequestWrapper req,
            ContentCachingResponseWrapper res,
            long durationMs,
            Exception thrown) {

        boolean isError = thrown != null || res.getStatus() >= 400;
        String title = isError ? "ERROR" : "RESPONSE";

        List<List<String>> sections = new ArrayList<>();
        List<String> meta = new ArrayList<>();
        meta.add("Status   : " + res.getStatus());
        meta.add("Method   : " + req.getMethod());
        meta.add("URL      : " + fullUrl(req));
        meta.add("Duration : " + durationMs + " ms");
        if (thrown != null) {
            meta.add("Error    : " + thrown.getClass().getSimpleName() + ": " + thrown.getMessage());
        }
        sections.add(meta);

        List<String> headers = readHeaders(Collections.enumeration(res.getHeaderNames()), res::getHeader);
        if (!headers.isEmpty()) {
            sections.add(headers);
        }

        String body = isLoggable(res.getContentType()) ? decode(res.getContentAsByteArray()) : "(binary)";
        if (!body.isEmpty()) {
            sections.add(formatBody(body));
        }

        String box = buildBox(title, sections);
        if (isError) {
            log.error("\n{}", box);
        } else {
            log.info("\n{}", box);
        }
    }

    private String fullUrl(HttpServletRequest req) {
        String query = req.getQueryString();
        return query == null || query.isEmpty()
                ? req.getRequestURI()
                : req.getRequestURI() + "?" + query;
    }

    private List<String> readHeaders(Enumeration<String> names, java.util.function.Function<String, String> getter) {
        List<String> lines = new ArrayList<>();
        while (names.hasMoreElements()) {
            String name = names.nextElement();
            if (lines.isEmpty()) {
                lines.add("Headers:");
            }
            lines.add("  " + name + ": " + getter.apply(name));
        }
        return lines;
    }

    private boolean isLoggable(String contentType) {
        if (contentType == null) {
            return true;
        }
        String lower = contentType.toLowerCase();
        return !lower.startsWith("image/")
                && !lower.startsWith("audio/")
                && !lower.startsWith("video/")
                && !lower.contains("octet-stream")
                && !lower.contains("multipart/");
    }

    private String decode(byte[] bytes) {
        return bytes.length == 0 ? "" : new String(bytes, StandardCharsets.UTF_8).trim();
    }

    private List<String> formatBody(String raw) {
        List<String> lines = new ArrayList<>();
        lines.add("Body:");
        String formatted = prettyJson(raw);
        for (String line : formatted.split("\n")) {
            lines.add("  " + line);
        }
        return lines;
    }

    private String prettyJson(String raw) {
        String trimmed = raw.trim();
        if (!(trimmed.startsWith("{") || trimmed.startsWith("["))) {
            return raw;
        }
        StringBuilder out = new StringBuilder();
        int indent = 0;
        boolean inString = false;
        boolean escape = false;

        for (int i = 0; i < trimmed.length(); i++) {
            char c = trimmed.charAt(i);
            if (escape) {
                out.append(c);
                escape = false;
                continue;
            }
            if (c == '\\' && inString) {
                out.append(c);
                escape = true;
                continue;
            }
            if (c == '"') {
                inString = !inString;
                out.append(c);
                continue;
            }
            if (inString) {
                out.append(c);
                continue;
            }
            switch (c) {
                case '{', '[' -> {
                    out.append(c);
                    if (i + 1 < trimmed.length() && trimmed.charAt(i + 1) != (c == '{' ? '}' : ']')) {
                        indent++;
                        out.append('\n').append("  ".repeat(indent));
                    }
                }
                case '}', ']' -> {
                    if (out.length() > 0 && out.charAt(out.length() - 1) != (c == '}' ? '{' : '[')) {
                        indent = Math.max(0, indent - 1);
                        out.append('\n').append("  ".repeat(indent));
                    }
                    out.append(c);
                }
                case ',' -> out.append(",\n").append("  ".repeat(indent));
                case ':' -> out.append(": ");
                default -> {
                    if (!Character.isWhitespace(c)) {
                        out.append(c);
                    }
                }
            }
        }
        return out.toString();
    }

    private String buildBox(String title, List<List<String>> sections) {
        int inner = BOX_WIDTH - 2;
        String label = " " + title + " ";
        int leftPad = (inner - label.length()) / 2;
        int rightPad = inner - label.length() - leftPad;

        StringBuilder sb = new StringBuilder();
        sb.append('┌').append("─".repeat(leftPad)).append(label).append("─".repeat(rightPad)).append("┐\n");
        for (int i = 0; i < sections.size(); i++) {
            if (i > 0) {
                sb.append('├').append("─".repeat(inner)).append("┤\n");
            }
            for (String line : sections.get(i)) {
                for (String wrapped : wrapLine(line, inner - 2)) {
                    sb.append("│ ").append(padRight(wrapped, inner - 2)).append(" │\n");
                }
            }
        }
        sb.append('└').append("─".repeat(inner)).append('┘');
        return sb.toString();
    }

    private List<String> wrapLine(String line, int maxWidth) {
        List<String> result = new ArrayList<>();
        for (String part : line.split("\n", -1)) {
            if (part.isEmpty()) {
                result.add("");
                continue;
            }
            for (int i = 0; i < part.length(); i += maxWidth) {
                result.add(part.substring(i, Math.min(i + maxWidth, part.length())));
            }
        }
        return result;
    }

    private String padRight(String text, int width) {
        return text.length() >= width ? text : text + " ".repeat(width - text.length());
    }
}
