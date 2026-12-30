package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.config.ApiResponse;
import com.flutter.bookstore.entity.Loai;
import com.flutter.bookstore.service.LoaiService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/loai")
@RequiredArgsConstructor
@SecurityRequirements
@Tag(name = "2. Danh mục sách", description = "API public lấy danh sách và chi tiết loại sách")
public class LoaiController {

    private final LoaiService loaiService;

    @GetMapping
    @Operation(summary = "Lấy tất cả danh mục sách")
    public ApiResponse<List<Loai>> getLoai() {
        return ApiResponse.success("Đã lấy danh sách loại thành công", loaiService.getAllLoai());
    }

    @GetMapping("/{maLoai}")
    @Operation(summary = "Lấy chi tiết một danh mục theo mã loại")
    public ApiResponse<Loai> getLoaiById(
            @Parameter(description = "Mã loại sách", example = "Tin") @PathVariable String maLoai) {
        return ApiResponse.success(loaiService.getById(maLoai));
    }
}
