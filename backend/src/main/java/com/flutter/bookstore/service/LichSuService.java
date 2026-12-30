package com.flutter.bookstore.service;

import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.flutter.bookstore.dto.LichSuItemDto;
import com.flutter.bookstore.dto.OrderSummaryDto;
import com.flutter.bookstore.entity.ChiTietHoaDon;
import com.flutter.bookstore.entity.HoaDon;
import com.flutter.bookstore.repository.ChiTietHoaDonRepository;
import com.flutter.bookstore.repository.HoaDonRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class LichSuService {
    private final HoaDonRepository hoaDonRepo;
    private final ChiTietHoaDonRepository chiTietRepo;

    @Transactional(readOnly = true)
    public List<LichSuItemDto> layLichSu(Long maKH) {
        List<HoaDon> dsHoaDon = hoaDonRepo.findByMaKHOrderByNgayMuaDesc(maKH);
        if (dsHoaDon.isEmpty()) {
            return List.of();
        }

        Map<Long, HoaDon> hoaDonMap = dsHoaDon.stream()
                .collect(Collectors.toMap(HoaDon::getMaHoaDon, Function.identity()));

        List<Long> dsMaHoaDon = dsHoaDon.stream()
                .map(HoaDon::getMaHoaDon)
                .toList();

        List<ChiTietHoaDon> dsChiTiet = chiTietRepo.findAllByMaHoaDonIn(dsMaHoaDon);

        return dsChiTiet.stream()
                .map(ct -> {
                    HoaDon hd = hoaDonMap.get(ct.getMaHoaDon());
                    boolean daThanhToan = Boolean.TRUE.equals(ct.getDaMua())
                            || (hd != null && Boolean.TRUE.equals(hd.getDaMua()));
                    long thanhTien = ct.getSach().getGia() * ct.getSoLuongMua();
                    return new LichSuItemDto(
                            ct.getMaHoaDon(),
                            ct.getMaChiTietHD(),
                            ct.getSach().getMaSach(),
                            ct.getSach().getTenSach(),
                            ct.getSoLuongMua(),
                            thanhTien,
                            ct.getSach().getAnh(),
                            daThanhToan,
                            hd != null ? hd.getNgayMua() : null);
                })
                .toList();
    }

    @Transactional(readOnly = true)
    public OrderSummaryDto layDonMoiNhat(Long maKH) {
        List<HoaDon> dsHoaDon = hoaDonRepo.findByMaKHOrderByNgayMuaDesc(maKH);
        if (dsHoaDon.isEmpty()) {
            return null;
        }
        HoaDon hd = dsHoaDon.get(0);
        List<ChiTietHoaDon> items = chiTietRepo.findAllByMaHoaDonIn(List.of(hd.getMaHoaDon()));
        int itemCount = items.stream().mapToInt(ChiTietHoaDon::getSoLuongMua).sum();
        long totalPrice = items.stream()
                .mapToLong(ct -> ct.getSach().getGia() * ct.getSoLuongMua())
                .sum();
        boolean daThanhToan = Boolean.TRUE.equals(hd.getDaMua());
        return new OrderSummaryDto(hd.getMaHoaDon(), itemCount, totalPrice, daThanhToan, hd.getNgayMua());
    }
}
