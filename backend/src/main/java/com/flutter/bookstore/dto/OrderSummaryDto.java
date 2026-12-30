package com.flutter.bookstore.dto;

import java.time.LocalDateTime;

public record OrderSummaryDto(
        Long maHoaDon,
        Integer itemCount,
        Long totalPrice,
        Boolean daMua,
        LocalDateTime ngayMua) {
}
