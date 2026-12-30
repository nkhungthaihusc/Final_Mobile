package com.flutter.bookstore.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.flutter.bookstore.entity.KhachHang;

public interface KhachHangRepository extends JpaRepository<KhachHang, Long> {
    Optional<KhachHang> findByTendn(String tendn);

    boolean existsByTendn(String tendn);
}
