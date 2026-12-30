package com.flutter.bookstore.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "loai")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Loai {
    @Id
    @Column(name = "maloai")
    private String maLoai;

    @Column(name = "tenloai")
    private String tenLoai;
}
