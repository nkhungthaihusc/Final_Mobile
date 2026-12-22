package com.flutter.bookstore.repository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import com.flutter.bookstore.entity.ChiTietHoaDon;

public interface ChiTietHoaDonRepository extends JpaRepository<ChiTietHoaDon, Long> {
    @Query("SELECT ct FROM ChiTietHoaDon ct JOIN FETCH ct.sach WHERE ct.mahoadon = :mahoadon AND ct.damua = false")
    List<ChiTietHoaDon> findGioHangByMahoadon(Long mahoadon);

    Optional<ChiTietHoaDon> findByMahoadonAndSachMasachAndDamuaFalse(Long mahoadon, String masach);

    void deleteByMahoadonAndDamuaFalse(Long mahoadon);
}