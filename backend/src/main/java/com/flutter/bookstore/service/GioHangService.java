package com.flutter.bookstore.service;

import java.time.LocalDateTime;
import java.util.List;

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
        HoaDon gio = hoaDonRepo.findFirstByMakhAndDamuaFalse(makh).orElse(null);
        if (gio == null) {
            return List.of();
        }
        return chiTietRepo.findGioHangByMahoadon(gio.getMahoadon()).stream()
                .map(ct -> new GioHangItemDto(
                        ct.getMachitiethd(),
                        ct.getSach().getMasach(),
                        ct.getSach().getTensach(),
                        ct.getSach().getTacgia(),
                        ct.getSach().getGia(),
                        ct.getSach().getAnh(),
                        ct.getSoluongmua()))
                .toList();
    }

    @Transactional
    public void themVaoGio(Long makh, String masach, int soluong) {
        if (soluong <= 0) {
            throw new IllegalArgumentException("Số lượng phải lớn hơn 0");
        }
        Sach sach = sachRepo.findById(masach)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy sách: " + masach));

        HoaDon gio = hoaDonRepo.findFirstByMakhAndDamuaFalse(makh)
                .orElseGet(() -> hoaDonRepo.save(new HoaDon(null, makh, LocalDateTime.now(), false)));

        ChiTietHoaDon ct = chiTietRepo
                .findByMahoadonAndSachMasachAndDamuaFalse(gio.getMahoadon(), masach)
                .orElse(null);

        if (ct != null) {
            ct.setSoluongmua(ct.getSoluongmua() + soluong);
            chiTietRepo.save(ct);
        } else {
            chiTietRepo.save(new ChiTietHoaDon(null, sach, soluong, gio.getMahoadon(), false));
        }
    }

    @Transactional
    public void capNhatSoLuong(Long machitiethd, int soluong) {
        if (soluong <= 0) {
            chiTietRepo.deleteById(machitiethd);
            return;
        }
        ChiTietHoaDon ct = chiTietRepo.findById(machitiethd)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mục giỏ hàng"));
        ct.setSoluongmua(soluong);
        chiTietRepo.save(ct);
    }

    @Transactional
    public void xoaMot(Long machitiethd) {
        chiTietRepo.deleteById(machitiethd);
    }

    @Transactional
    public void xoaTatCa(Long makh) {
        hoaDonRepo.findFirstByMakhAndDamuaFalse(makh)
                .ifPresent(gio -> chiTietRepo.deleteByMahoadonAndDamuaFalse(gio.getMahoadon()));
    }
    @Transactional
public void thanhToan(Long makh, List<Long> dsMaChiTiet) {
    if (dsMaChiTiet == null || dsMaChiTiet.isEmpty()) {
        throw new IllegalArgumentException("Vui lòng chọn ít nhất 1 cuốn sách để thanh toán");
    }

    HoaDon gio = hoaDonRepo.findFirstByMakhAndDamuaFalse(makh)
            .orElseThrow(() -> new IllegalArgumentException("Giỏ hàng đang trống"));

    List<ChiTietHoaDon> tatCa = chiTietRepo.findGioHangByMahoadon(gio.getMahoadon());
    List<ChiTietHoaDon> canMua = tatCa.stream()
            .filter(ct -> dsMaChiTiet.contains(ct.getMachitiethd()))
            .toList();

    if (canMua.isEmpty()) {
        throw new IllegalArgumentException("Không tìm thấy sản phẩm hợp lệ để thanh toán");
    }

    for (ChiTietHoaDon ct : canMua) {
        Sach sach = ct.getSach();
        long tonKho = sach.getSoluong() != null ? sach.getSoluong() : 0L;
        if (tonKho < ct.getSoluongmua()) {
            throw new IllegalArgumentException("Sách '" + sach.getTensach() + "' không đủ số lượng tồn kho");
        }
        sach.setSoluong(tonKho - ct.getSoluongmua());
        sachRepo.save(sach);
    }

    if (canMua.size() == tatCa.size()) {
        gio.setDamua(true);
        gio.setNgaymua(LocalDateTime.now());
        hoaDonRepo.save(gio);
        for (ChiTietHoaDon ct : canMua) {
            ct.setDamua(true);
        }
    } else {
        HoaDon hoaDonMoi = hoaDonRepo.save(new HoaDon(null, makh, LocalDateTime.now(), true));
        for (ChiTietHoaDon ct : canMua) {
            ct.setMahoadon(hoaDonMoi.getMahoadon());
            ct.setDamua(true);
        }
    }
    chiTietRepo.saveAll(canMua);
}
}