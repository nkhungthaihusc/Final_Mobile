package com.flutter.bookstore.service;

import java.util.NoSuchElementException;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.flutter.bookstore.dto.AuthResponse;
import com.flutter.bookstore.dto.ChangePasswordRequest;
import com.flutter.bookstore.dto.KhachHangDto;
import com.flutter.bookstore.dto.LoginRequest;
import com.flutter.bookstore.dto.RegisterRequest;
import com.flutter.bookstore.dto.UpdateProfileRequest;
import com.flutter.bookstore.entity.KhachHang;
import com.flutter.bookstore.repository.KhachHangRepository;
import com.flutter.bookstore.security.JwtService;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class KhachHangService {

    private final KhachHangRepository khachHangRepo;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Transactional(readOnly = true)
    public AuthResponse dangNhap(LoginRequest request) {
        String tendn = request.tendn().trim();
        KhachHang kh = khachHangRepo.findByTendn(tendn)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Tên đăng nhập hoặc mật khẩu không chính xác"));

        if (!passwordEncoder.matches(request.pass(), kh.getPass())) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED, "Tên đăng nhập hoặc mật khẩu không chính xác");
        }

        String token = jwtService.generateToken(kh.getMakh(), kh.getTendn());
        return AuthResponse.bearer(token, KhachHangDto.fromEntity(kh));
    }

    @Transactional
    public AuthResponse dangKy(RegisterRequest request) {
        String tendn = request.tendn().trim();
        if (khachHangRepo.existsByTendn(tendn)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Tên đăng nhập đã tồn tại");
        }

        KhachHang kh = new KhachHang();
        kh.setHoten(request.hoten().trim());
        kh.setDiachi(request.diachi().trim());
        kh.setSodt(request.sodt().trim());
        kh.setEmail(request.email().trim());
        kh.setTendn(tendn);
        kh.setPass(passwordEncoder.encode(request.pass()));

        KhachHang saved = khachHangRepo.save(kh);
        String token = jwtService.generateToken(saved.getMakh(), saved.getTendn());
        return AuthResponse.bearer(token, KhachHangDto.fromEntity(saved));
    }

    @Transactional(readOnly = true)
    public KhachHangDto layThongTin(Long maKH) {
        return KhachHangDto.fromEntity(findOrThrow(maKH));
    }

    @Transactional
    public KhachHangDto capNhatThongTin(Long maKH, UpdateProfileRequest request) {
        KhachHang kh = findOrThrow(maKH);
        kh.setHoten(request.hoten().trim());
        kh.setDiachi(request.diachi().trim());
        kh.setSodt(request.sodt().trim());
        kh.setEmail(request.email().trim());
        return KhachHangDto.fromEntity(khachHangRepo.save(kh));
    }

    @Transactional
    public void doiMatKhau(Long maKH, ChangePasswordRequest request) {
        KhachHang kh = findOrThrow(maKH);
        if (!passwordEncoder.matches(request.oldPassword(), kh.getPass())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Mật khẩu hiện tại không đúng");
        }
        kh.setPass(passwordEncoder.encode(request.newPassword()));
        khachHangRepo.save(kh);
    }

    private KhachHang findOrThrow(Long maKH) {
        return khachHangRepo.findById(maKH)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy khách hàng: " + maKH));
    }
}
