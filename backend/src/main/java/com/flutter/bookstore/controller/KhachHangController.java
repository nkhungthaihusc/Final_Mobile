package com.flutter.bookstore.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.config.ApiResponse;
import com.flutter.bookstore.dto.AuthResponse;
import com.flutter.bookstore.dto.ChangePasswordRequest;
import com.flutter.bookstore.dto.KhachHangDto;
import com.flutter.bookstore.dto.LoginRequest;
import com.flutter.bookstore.dto.RegisterRequest;
import com.flutter.bookstore.dto.UpdateProfileRequest;
import com.flutter.bookstore.security.AuthUser;
import com.flutter.bookstore.service.KhachHangService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "1. Xác thực & Tài khoản", description = "Đăng nhập, đăng ký, đăng xuất, xem/sửa hồ sơ và đổi mật khẩu (JWT)")
public class KhachHangController {

    private final KhachHangService khachHangService;

    @PostMapping("/login")
    @SecurityRequirements
    @Operation(summary = "Đăng nhập", description = "Trả về JWT token (`data.token`) và thông tin khách hàng (`data.user`)")
    public ResponseEntity<ApiResponse<AuthResponse>> dangNhap(@Valid @RequestBody LoginRequest request) {
        AuthResponse auth = khachHangService.dangNhap(request);
        return ResponseEntity.ok(ApiResponse.success("Đăng nhập thành công", auth));
    }

    @PostMapping("/register")
    @SecurityRequirements
    @Operation(summary = "Đăng ký tài khoản", description = "Tạo tài khoản mới và trả về luôn JWT token (`data.token`)")
    public ResponseEntity<ApiResponse<AuthResponse>> dangKy(@Valid @RequestBody RegisterRequest request) {
        AuthResponse auth = khachHangService.dangKy(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Đăng ký thành công", auth));
    }

    @PostMapping("/logout")
    @SecurityRequirements
    @Operation(summary = "Đăng xuất", description = "JWT stateless: phía client xóa token đã lưu")
    public ResponseEntity<ApiResponse<Void>> dangXuat() {
        return ResponseEntity.ok(ApiResponse.success("Đăng xuất thành công"));
    }

    @GetMapping("/me")
    @Operation(summary = "Lấy thông tin tài khoản hiện tại", description = "Cần Bearer JWT token")
    public ResponseEntity<ApiResponse<KhachHangDto>> layThongTin(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user) {
        return ResponseEntity.ok(ApiResponse.success(khachHangService.layThongTin(user.maKH())));
    }

    @PutMapping("/profile")
    @Operation(summary = "Cập nhật thông tin cá nhân", description = "Cần Bearer JWT token")
    public ResponseEntity<ApiResponse<KhachHangDto>> capNhatThongTin(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Valid @RequestBody UpdateProfileRequest request) {
        KhachHangDto updated = khachHangService.capNhatThongTin(user.maKH(), request);
        return ResponseEntity.ok(ApiResponse.success("Cập nhật thông tin thành công", updated));
    }

    @PutMapping("/change-password")
    @Operation(summary = "Đổi mật khẩu", description = "Cần Bearer JWT token")
    public ResponseEntity<ApiResponse<Void>> doiMatKhau(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Valid @RequestBody ChangePasswordRequest request) {
        khachHangService.doiMatKhau(user.maKH(), request);
        return ResponseEntity.ok(ApiResponse.success("Đổi mật khẩu thành công"));
    }
}
