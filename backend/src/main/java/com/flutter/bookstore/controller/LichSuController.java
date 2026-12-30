package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.flutter.bookstore.config.ApiResponse;
import com.flutter.bookstore.dto.LichSuItemDto;
import com.flutter.bookstore.dto.OrderSummaryDto;
import com.flutter.bookstore.security.AuthUser;
import com.flutter.bookstore.service.LichSuService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/lichsu")
@RequiredArgsConstructor
@Tag(name = "5. Lịch sử mua hàng", description = "Xem lịch sử đơn hàng và tóm tắt đơn mới nhất (cần Bearer JWT đúng chủ tài khoản)")
public class LichSuController {
    private final LichSuService lichSuService;

    @GetMapping("/{maKH}")
    @Operation(summary = "Lấy danh sách lịch sử mua hàng")
    public ApiResponse<List<LichSuItemDto>> layLichSu(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã khách hàng (phải khớp với JWT)") @PathVariable Long maKH) {
        user.requireOwner(maKH);
        return ApiResponse.success("Đã lấy lịch sử mua hàng thành công", lichSuService.layLichSu(maKH));
    }

    @GetMapping("/{maKH}/moi-nhat")
    @Operation(summary = "Lấy tóm tắt đơn hàng mới nhất", description = "Dùng cho thẻ đơn gần nhất trên Trang chủ")
    public ApiResponse<OrderSummaryDto> layDonMoiNhat(
            @Parameter(hidden = true) @AuthenticationPrincipal AuthUser user,
            @Parameter(description = "Mã khách hàng (phải khớp với JWT)") @PathVariable Long maKH) {
        user.requireOwner(maKH);
        return ApiResponse.success(lichSuService.layDonMoiNhat(maKH));
    }
}
