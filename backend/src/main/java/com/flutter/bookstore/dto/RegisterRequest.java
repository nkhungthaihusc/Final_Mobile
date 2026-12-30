package com.flutter.bookstore.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RegisterRequest(
        @NotBlank(message = "Vui lòng nhập họ tên") String hoten,
        @NotBlank(message = "Vui lòng nhập địa chỉ") String diachi,
        @NotBlank(message = "Vui lòng nhập số điện thoại") String sodt,
        @NotBlank(message = "Vui lòng nhập email") @Email(message = "Email không đúng định dạng") String email,
        @NotBlank(message = "Vui lòng nhập tên đăng nhập") @Size(min = 3, max = 30, message = "Tên đăng nhập phải từ 3 đến 30 ký tự") String tendn,
        @NotBlank(message = "Vui lòng nhập mật khẩu") @Size(min = 8, message = "Mật khẩu phải có ít nhất 8 ký tự") String pass) {
}
