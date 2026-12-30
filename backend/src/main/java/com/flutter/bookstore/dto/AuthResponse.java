package com.flutter.bookstore.dto;

public record AuthResponse(
        String token,
        String tokenType,
        KhachHangDto user) {

    public static AuthResponse bearer(String token, KhachHangDto user) {
        return new AuthResponse(token, "Bearer", user);
    }
}
