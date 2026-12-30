package com.flutter.bookstore.service;

import java.time.LocalDateTime;
import java.util.List;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.flutter.bookstore.dto.GioHangItemDto;
import com.flutter.bookstore.entity.ChiTietHoaDon;
import com.flutter.bookstore.entity.HoaDon;
import com.flutter.bookstore.entity.Sach;
import com.flutter.bookstore.repository.ChiTietHoaDonRepository;
import com.flutter.bookstore.repository.HoaDonRepository;
import com.flutter.bookstore.repository.SachRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class GioHangService {
    private final HoaDonRepository hoaDonRepo;
    private final ChiTietHoaDonRepository chiTietRepo;
    private final SachRepository sachRepo;

    @Transactional(readOnly = true)
    public List<GioHangItemDto> layGioHang(Long makh) {
        HoaDon gio = hoaDonRepo.findFirstByMaKHAndDaMuaFalse(makh).orElse(null);
        if (gio == null) {
            return List.of();
        }
        return chiTietRepo.findGioHangByMaHoaDon(gio.getMaHoaDon()).stream()
                .map(ct -> new GioHangItemDto(
                        ct.getMaChiTietHD(),
                        ct.getSach().getMaSach(),
                        ct.getSach().getTenSach(),
                        ct.getSach().getTacGia(),
                        ct.getSach().getGia(),
                        ct.getSach().getAnh(),
                        ct.getSoLuongMua()))
                .toList();
    }

    @Transactional
    public void themVaoGio(Long makh, String masach, int soluong) {
        if (soluong <= 0) {
            throw new IllegalArgumentException("Số lượng phải lớn hơn 0");
        }
        Sach sach = sachRepo.findById(masach)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sách: " + masach));

        HoaDon gio = hoaDonRepo.findFirstByMaKHAndDaMuaFalse(makh)
                .orElseGet(() -> hoaDonRepo.save(new HoaDon(null, makh, LocalDateTime.now(), false)));

        ChiTietHoaDon ct = chiTietRepo
                .findByMaHoaDonAndSachMaSachAndDaMuaFalse(gio.getMaHoaDon(), masach)
                .orElse(null);

        if (ct != null) {
            ct.setSoLuongMua(ct.getSoLuongMua() + soluong);
            chiTietRepo.save(ct);
        } else {
            chiTietRepo.save(new ChiTietHoaDon(null, sach, soluong, gio.getMaHoaDon(), false));
        }
    }

    @Transactional
    public void capNhatSoLuong(Long maKH, Long machitiethd, int soluong) {
        ChiTietHoaDon ct = chiTietRepo.findById(machitiethd)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mục giỏ hàng"));
        verifyItemOwner(maKH, ct);
        if (soluong <= 0) {
            chiTietRepo.deleteById(machitiethd);
            return;
        }
        ct.setSoLuongMua(soluong);
        chiTietRepo.save(ct);
    }

    @Transactional
    public void xoaMot(Long maKH, Long machitiethd) {
        ChiTietHoaDon ct = chiTietRepo.findById(machitiethd)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mục giỏ hàng"));
        verifyItemOwner(maKH, ct);
        chiTietRepo.deleteById(machitiethd);
    }

    private void verifyItemOwner(Long maKH, ChiTietHoaDon ct) {
        HoaDon hd = hoaDonRepo.findById(ct.getMaHoaDon())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy giỏ hàng"));
        if (!maKH.equals(hd.getMaKH())) {
            throw new AccessDeniedException("Bạn không có quyền thao tác mục giỏ hàng này");
        }
    }

    @Transactional
    public void xoaTatCa(Long makh) {
        hoaDonRepo.findFirstByMaKHAndDaMuaFalse(makh)
                .ifPresent(gio -> chiTietRepo.deleteByMaHoaDonAndDaMuaFalse(gio.getMaHoaDon()));
    }

    @Transactional
    public void thanhToan(Long makh, List<Long> dsMaChiTiet) {
        if (dsMaChiTiet == null || dsMaChiTiet.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn ít nhất 1 cuốn sách để thanh toán");
        }

        HoaDon gio = hoaDonRepo.findFirstByMaKHAndDaMuaFalse(makh)
                .orElseThrow(() -> new IllegalArgumentException("Giỏ hàng đang trống"));

        List<ChiTietHoaDon> tatCa = chiTietRepo.findGioHangByMaHoaDon(gio.getMaHoaDon());
        List<ChiTietHoaDon> canMua = tatCa.stream()
                .filter(ct -> dsMaChiTiet.contains(ct.getMaChiTietHD()))
                .toList();

        if (canMua.isEmpty()) {
            throw new IllegalArgumentException("Không tìm thấy sản phẩm hợp lệ để thanh toán");
        }

        for (ChiTietHoaDon ct : canMua) {
            Sach sach = ct.getSach();
            long tonKho = sach.getSoLuong() != null ? sach.getSoLuong() : 0L;
            if (tonKho < ct.getSoLuongMua()) {
                throw new IllegalArgumentException("Sách '" + sach.getTenSach() + "' không đủ số lượng tồn kho");
            }
            sach.setSoLuong(tonKho - ct.getSoLuongMua());
            sachRepo.save(sach);
        }

        if (canMua.size() == tatCa.size()) {
            gio.setDaMua(true);
            gio.setNgayMua(LocalDateTime.now());
            hoaDonRepo.save(gio);
            for (ChiTietHoaDon ct : canMua) {
                ct.setDaMua(true);
            }
        } else {
            HoaDon hoaDonMoi = hoaDonRepo.save(new HoaDon(null, makh, LocalDateTime.now(), true));
            for (ChiTietHoaDon ct : canMua) {
                ct.setMaHoaDon(hoaDonMoi.getMaHoaDon());
                ct.setDaMua(true);
            }
        }
        chiTietRepo.saveAll(canMua);
    }
}
