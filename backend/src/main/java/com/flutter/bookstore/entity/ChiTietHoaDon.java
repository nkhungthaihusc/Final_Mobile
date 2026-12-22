package com.flutter.bookstore.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "ChiTietHoaDon")
@Getter @Setter
@NoArgsConstructor @AllArgsConstructor
public class ChiTietHoaDon {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MaChiTietHD")
    private Long machitiethd;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "MaSach")
    private Sach sach;

    @Column(name = "SoLuongMua")
    private Integer soluongmua;

    @Column(name = "MaHoaDon")
    private Long mahoadon;

    @Column(name = "damua")
    private Boolean damua;
}