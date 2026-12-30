package com.flutter.bookstore.service;

import java.util.List;
import java.util.NoSuchElementException;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.flutter.bookstore.entity.Loai;
import com.flutter.bookstore.repository.LoaiRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class LoaiService {

    private final LoaiRepository loaiRepository;

    @Transactional(readOnly = true)
    public List<Loai> getAllLoai() {
        return loaiRepository.findAll();
    }

    @Transactional(readOnly = true)
    public Loai getById(String maLoai) {
        return loaiRepository.findById(maLoai)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy loại sách: " + maLoai));
    }
}
