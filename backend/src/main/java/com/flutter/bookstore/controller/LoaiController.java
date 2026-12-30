package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.config.ApiResponse;
import com.flutter.bookstore.entity.Loai;
import com.flutter.bookstore.service.LoaiService;

@RestController
@RequestMapping("/api/loai")
public class LoaiController {
    
    @Autowired
    LoaiService loaiService;

    @GetMapping
    public ApiResponse<List<Loai>> getLoai(){
        return ApiResponse.success("Đã lấy danh sách loại thành công",loaiService.getAllLoai());
    }
}
