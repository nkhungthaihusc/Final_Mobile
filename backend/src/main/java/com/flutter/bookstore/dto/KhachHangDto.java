package com.flutter.bookstore.dto;

import com.flutter.bookstore.entity.KhachHang;

public record KhachHangDto(
        Long makh,
        String hoten,
        String diachi,
        String sodt,
        String email,
        String tendn) {

    public static KhachHangDto fromEntity(KhachHang kh) {
        return new KhachHangDto(
                kh.getMakh(),
                kh.getHoten(),
                kh.getDiachi(),
                kh.getSodt(),
                kh.getEmail(),
                kh.getTendn());
    }
}
