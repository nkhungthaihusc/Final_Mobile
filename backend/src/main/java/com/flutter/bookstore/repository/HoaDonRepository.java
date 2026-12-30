package com.flutter.bookstore.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.flutter.bookstore.entity.HoaDon;

public interface HoaDonRepository extends JpaRepository<HoaDon, Long> {
    Optional<HoaDon> findFirstByMaKHAndDaMuaFalse(Long maKH);

    List<HoaDon> findByMaKHOrderByNgayMuaDesc(Long maKH);
}
