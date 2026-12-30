package com.flutter.bookstore.security;

import org.springframework.security.access.AccessDeniedException;

public record AuthUser(Long maKH, String tenDn) {

    public void requireOwner(Long targetMaKH) {
        if (targetMaKH == null || !maKH.equals(targetMaKH)) {
            throw new AccessDeniedException("Bạn không có quyền truy cập dữ liệu của khách hàng khác");
        }
    }
}
