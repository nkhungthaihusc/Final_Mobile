package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.web.bind.annotation.*;

import com.flutter.bookstore.dto.GioHangItemDto;
import com.flutter.bookstore.service.GioHangService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/giohang")
@CrossOrigin
@RequiredArgsConstructor
public class GioHangController {
    private final GioHangService gioHangService;

    @GetMapping("/{makh}")
    public List<GioHangItemDto> layGioHang(@PathVariable Long makh) {
        return gioHangService.layGioHang(makh);
    }

    @PostMapping("/them")
    public void themVaoGio(@RequestBody ThemRequest req) {
        gioHangService.themVaoGio(req.makh(), req.masach(), req.soluong());
    }

    @PutMapping("/{machitiethd}")
    public void capNhatSoLuong(@PathVariable Long machitiethd, @RequestParam int soluong) {
        gioHangService.capNhatSoLuong(machitiethd, soluong);
    }

    @DeleteMapping("/{machitiethd}")
    public void xoaMot(@PathVariable Long machitiethd) {
        gioHangService.xoaMot(machitiethd);
    }

    @DeleteMapping("/xoa-tat-ca/{makh}")
    public void xoaTatCa(@PathVariable Long makh) {
        gioHangService.xoaTatCa(makh);
    }

    public record ThemRequest(Long makh, String masach, int soluong) {
    }

    @PostMapping("/thanhtoan")
    public void thanhToan(@RequestBody ThanhToanRequest req) {
        gioHangService.thanhToan(req.makh(), req.dsMaChiTiet());
    }

    public record ThanhToanRequest(Long makh, List<Long> dsMaChiTiet) {
    }
}