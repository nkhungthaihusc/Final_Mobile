package com.flutter.bookstore.entity;

import java.time.LocalDateTime;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "hoadon")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class HoaDon {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MaHoaDon")
    private Long mahoadon;

    @Column(name = "makh")
    private Long makh;

    @Column(name = "NgayMua")
    private LocalDateTime ngaymua;

    @Column(name = "damua")
    private Boolean damua;
}