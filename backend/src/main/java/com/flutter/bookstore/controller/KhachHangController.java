package com.flutter.bookstore.controller;

import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import com.flutter.bookstore.entity.KhachHang;
import com.flutter.bookstore.service.KhachHangService;

import io.swagger.v3.oas.annotations.parameters.RequestBody;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/api/auth")
public class KhachHangController {
	@Autowired
    private KhachHangService khser;

    @Autowired
    private BCryptPasswordEncoder passEncoder;

    // DTO nhận dữ liệu đăng nhập từ Flutter
    public record LoginRequest(
        String tendn,
        String pass
    ) {}

    // DTO nhận dữ liệu đăng ký từ Flutter
    public record RegisterRequest(
        String hoten,
        String diachi,
        String sodt,
        String email,
        String tendn,
        String pass
    ) {}

    // Hàm tạo phản hồi JSON
    private ResponseEntity<Map<String, Object>> response(
            HttpStatus status,
            boolean success,
            String message) {

        return ResponseEntity.status(status).body(
            Map.of(
                "success", success,
                "message", message
            )
        );
    }

    // =========================
    // ĐĂNG NHẬP
    // =========================

    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> dangNhap(
            @RequestBody LoginRequest request,
            HttpSession session) {

        if (request.tendn() == null ||
            request.pass() == null ||
            request.tendn().isBlank() ||
            request.pass().isEmpty()) {

            return response(
                HttpStatus.BAD_REQUEST,
                false,
                "Vui lòng nhập đầy đủ thông tin."
            );
        }

        String tendn = request.tendn().trim();

        KhachHang kh = khser.timkh(tendn);

        if (kh == null ||
            !passEncoder.matches(request.pass(), kh.getPass())) {

            return response(
                HttpStatus.UNAUTHORIZED,
                false,
                "Tên đăng nhập hoặc mật khẩu không chính xác."
            );
        }

        // Lưu khách hàng vào session
        session.setAttribute("kh", kh);

        return response(
            HttpStatus.OK,
            true,
            "Đăng nhập thành công."
        );
    }

    // =========================
    // ĐĂNG KÝ
    // =========================

    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> dangKy(
            @RequestBody RegisterRequest request) {

        if (request.hoten() == null ||
            request.diachi() == null ||
            request.sodt() == null ||
            request.email() == null ||
            request.tendn() == null ||
            request.pass() == null ||
            request.hoten().isBlank() ||
            request.diachi().isBlank() ||
            request.sodt().isBlank() ||
            request.email().isBlank() ||
            request.tendn().isBlank() ||
            request.pass().isEmpty()) {

            return response(
                HttpStatus.BAD_REQUEST,
                false,
                "Vui lòng nhập đầy đủ thông tin."
            );
        }

        String tendn = request.tendn().trim();

        // Kiểm tra tên đăng nhập đã tồn tại
        if (khser.timkh(tendn) != null) {

            return response(
                HttpStatus.CONFLICT,
                false,
                "Tên đăng nhập đã tồn tại."
            );
        }

        // Mã hóa mật khẩu
        String mkmh = passEncoder.encode(request.pass());

        // Tạo khách hàng
        KhachHang kh = new KhachHang();
        kh.setHoten(request.hoten().trim());
        kh.setDiachi(request.diachi().trim());
        kh.setSodt(request.sodt().trim());
        kh.setEmail(request.email().trim());
        kh.setTendn(tendn);
        kh.setMakh(mkmh);

        // Lưu vào database
        khser.themKhachHang(kh);

        return response(
            HttpStatus.CREATED,
            true,
            "Đăng ký thành công."
        );
    }

    // =========================
    // ĐĂNG XUẤT
    // =========================

    @PostMapping("/logout")
    public ResponseEntity<Map<String, Object>> dangXuat(
            HttpServletRequest request) {

        // Lấy session hiện tại, không tự tạo session mới
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        return response(
            HttpStatus.OK,
            true,
            "Đăng xuất thành công."
        );
    }
}
