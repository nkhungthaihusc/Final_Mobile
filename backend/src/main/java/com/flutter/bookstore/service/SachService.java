package com.flutter.bookstore.service;

import java.util.List;
import java.util.NoSuchElementException;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.flutter.bookstore.entity.Sach;
import com.flutter.bookstore.repository.SachRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class SachService {

    private final SachRepository sachRepository;

    @Transactional(readOnly = true)
    public List<Sach> getBooks(String maLoai, String search) {
        String cleanLoai = maLoai == null ? "" : maLoai.trim();
        String cleanSearch = search == null ? "" : search.trim();
        if (cleanLoai.isEmpty() && cleanSearch.isEmpty()) {
            return sachRepository.findAll();
        }
        return sachRepository.searchBooks(cleanLoai, cleanSearch);
    }

    @Transactional(readOnly = true)
    public Sach getBookById(String maSach) {
        return sachRepository.findById(maSach)
                .orElseThrow(() -> new NoSuchElementException("Không tìm thấy sách: " + maSach));
    }
}
