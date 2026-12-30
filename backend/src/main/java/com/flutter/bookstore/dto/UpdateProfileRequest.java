package com.flutter.bookstore.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record UpdateProfileRequest(
        @NotBlank(message = "Vui lòng nhập họ tên") String hoten,
        @NotBlank(message = "Vui lòng nhập địa chỉ") String diachi,
        @NotBlank(message = "Vui lòng nhập số điện thoại") String sodt,
        @NotBlank(message = "Vui lòng nhập email") @Email(message = "Email không đúng định dạng") String email) {
}
