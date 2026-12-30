package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.dto.GioHangItemDto;
import com.flutter.bookstore.security.AuthUser;
import com.flutter.bookstore.service.GioHangService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/giohang")
@RequiredArgsConstructor
@Tag(name = "4. Giỏ hàng", description = "Quản lý giỏ hàng và thanh toán (cần Bearer JWT đúng chủ tài khoản)")
public class GioHangController {
    private final GioHangService gioHangService;

    @GetMapping("/{makh}")
    @Operation(summary = "Lấy danh sách sản phẩm trong giỏ hàng", description = "Trả trực tiếp mảng JSON `List<GioHangItemDto>`")
    public List<GioHangItemDto> layGioHang(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã khách hàng (phải khớp với JWT)") @PathVariable Long makh) {
        user.requireOwner(makh);
        return gioHangService.layGioHang(makh);
    }

    @PostMapping("/them")
    @Operation(summary = "Thêm sách vào giỏ hàng")
    public void themVaoGio(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @RequestBody ThemRequest req) {
        user.requireOwner(req.makh());
        gioHangService.themVaoGio(req.makh(), req.masach(), req.soluong());
    }

    @PutMapping("/{machitiethd}")
    @Operation(summary = "Cập nhật số lượng một mục giỏ hàng", description = "Nếu `soluong <= 0` sẽ tự xóa mục đó")
    public void capNhatSoLuong(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã chi tiết hóa đơn") @PathVariable Long machitiethd,
            @Parameter(description = "Số lượng mới") @RequestParam int soluong) {
        gioHangService.capNhatSoLuong(user.maKH(), machitiethd, soluong);
    }

    @DeleteMapping("/{machitiethd}")
    @Operation(summary = "Xóa một sản phẩm khỏi giỏ hàng")
    public void xoaMot(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã chi tiết hóa đơn") @PathVariable Long machitiethd) {
        gioHangService.xoaMot(user.maKH(), machitiethd);
    }

    @DeleteMapping("/xoa-tat-ca/{makh}")
    @Operation(summary = "Xóa toàn bộ giỏ hàng của khách hàng")
    public void xoaTatCa(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã khách hàng (phải khớp với JWT)") @PathVariable Long makh) {
        user.requireOwner(makh);
        gioHangService.xoaTatCa(makh);
    }

    @PostMapping("/thanhtoan")
    @Operation(summary = "Thanh toán các mục đã chọn trong giỏ hàng")
    public void thanhToan(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @RequestBody ThanhToanRequest req) {
        user.requireOwner(req.makh());
        gioHangService.thanhToan(req.makh(), req.dsMaChiTiet());
    }

    public record ThemRequest(Long makh, String masach, int soluong) {
    }

    public record ThanhToanRequest(Long makh, List<Long> dsMaChiTiet) {
    }
}
