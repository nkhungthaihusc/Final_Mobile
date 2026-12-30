package com.flutter.bookstore.entity;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "sach")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Sach {
    @Id
    @Column(name = "masach")
    private String maSach;

    @Column(name = "tensach")
    private String tenSach;

    @Column(name = "soluong")
    private Long soLuong;

    @Column(name = "gia")
    private Long gia;

    @Column(name = "maloai")
    private String maLoai;

    @Column(name = "sotap")
    private String soTap;

    @Column(name = "anh")
    private String anh;

    @Column(name = "NgayNhap")
    private LocalDateTime ngayNhap;

    @Column(name = "tacgia")
    private String tacGia;
}