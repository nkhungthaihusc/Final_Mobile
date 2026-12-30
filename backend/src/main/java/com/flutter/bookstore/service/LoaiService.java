package com.flutter.bookstore.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.flutter.bookstore.entity.Loai;
import com.flutter.bookstore.repository.LoaiRepository;

@Service
public class LoaiService {

    @Autowired
    LoaiRepository loaiRepository;

    public List<Loai> getAllLoai(){
        return loaiRepository.findAll();
    }
}
