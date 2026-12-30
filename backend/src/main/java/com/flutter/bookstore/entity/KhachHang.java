package com.flutter.bookstore.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "KhachHang")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class KhachHang {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "makh")
    private Long makh;

    @Column(name = "hoten")
    private String hoten;

    @Column(name = "diachi")
    private String diachi;

    @Column(name = "sodt")
    private String sodt;

    @Column(name = "email")
    private String email;

    @Column(name = "tendn")
    private String tendn;

    @JsonIgnore
    @Column(name = "pass")
    private String pass;
}
