package com.flutter.bookstore.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.flutter.bookstore.entity.ChiTietHoaDon;

public interface ChiTietHoaDonRepository extends JpaRepository<ChiTietHoaDon, Long> {
    @Query("SELECT ct FROM ChiTietHoaDon ct JOIN FETCH ct.sach WHERE ct.maHoaDon = :maHoaDon AND ct.daMua = false")
    List<ChiTietHoaDon> findGioHangByMaHoaDon(Long maHoaDon);

    Optional<ChiTietHoaDon> findByMaHoaDonAndSachMaSachAndDaMuaFalse(Long maHoaDon, String maSach);

    void deleteByMaHoaDonAndDaMuaFalse(Long maHoaDon);

    @Query("SELECT ct FROM ChiTietHoaDon ct JOIN FETCH ct.sach WHERE ct.maHoaDon IN :dsMaHoaDon")
    List<ChiTietHoaDon> findAllByMaHoaDonIn(List<Long> dsMaHoaDon);
}
