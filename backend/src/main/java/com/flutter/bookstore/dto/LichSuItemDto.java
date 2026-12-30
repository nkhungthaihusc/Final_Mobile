package com.flutter.bookstore.dto;

import java.time.LocalDateTime;

public record LichSuItemDto(
        Long maHoaDon,
        Long maChiTietHD,
        String maSach,
        String tenSach,
        Integer soLuongMua,
        Long gia,
        String anh,
        Boolean daMua,
        LocalDateTime ngayMua) {
}
