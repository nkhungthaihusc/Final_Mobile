package com.flutter.bookstore.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.flutter.bookstore.entity.KhachHang;

@Repository
public interface KhachHangRepository extends JpaRepository<KhachHang, Long>{
	public KhachHang findByTendn(String tendn);
}
