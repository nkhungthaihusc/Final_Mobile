package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.config.ApiResponse;
import com.flutter.bookstore.entity.Sach;
import com.flutter.bookstore.service.SachService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/sach")
@RequiredArgsConstructor
@SecurityRequirements
@Tag(name = "3. Sách", description = "API public xem, tìm kiếm và lọc sách theo danh mục")
public class SachController {

    private final SachService sachService;

    @GetMapping
    @Operation(summary = "Lấy danh sách sách", description = "Hỗ trợ lọc theo mã loại (`maLoai`) và tìm theo tên/tác giả (`search`)")
    public ApiResponse<List<Sach>> getBooks(
            @Parameter(description = "Mã loại sách (tùy chọn)") @RequestParam(required = false) String maLoai,
            @Parameter(description = "Từ khóa tên sách hoặc tác giả (tùy chọn)") @RequestParam(required = false) String search) {
        return ApiResponse.success("Đã lấy danh sách sách thành công", sachService.getBooks(maLoai, search));
    }

    @GetMapping("/{maSach}")
    @Operation(summary = "Lấy chi tiết một cuốn sách theo mã sách")
    public ApiResponse<Sach> getBookById(
            @Parameter(description = "Mã sách") @PathVariable String maSach) {
        return ApiResponse.success(sachService.getBookById(maSach));
    }
}
