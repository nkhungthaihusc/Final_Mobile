package com.flutter.bookstore.entity;

import java.time.LocalDateTime;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "sach")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Sach {
    @Id
    @Column(name = "masach")
    private String masach;

    @Column(name = "tensach")
    private String tensach;

    @Column(name = "soluong")
    private Long soluong;

    @Column(name = "gia")
    private Long gia;

    @Column(name = "maloai")
    private String maloai;

    @Column(name = "sotap")
    private String sotap;

    @Column(name = "anh")
    private String anh;

    @Column(name = "NgayNhap")
    private LocalDateTime ngaynhap;

    @Column(name = "tacgia")
    private String tacgia;
}