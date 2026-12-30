package com.flutter.bookstore.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.flutter.bookstore.entity.KhachHang;
import com.flutter.bookstore.repository.KhachHangRepository;

@Service
public class KhachHangService {
	@Autowired
	private KhachHangRepository khrepo;
	
	public KhachHang timkh(String tendn) {
		return khrepo.findByTendn(tendn);
	}
	
	public KhachHang themKhachHang(KhachHang kh) {
		return khrepo.save(kh);
	}
}
