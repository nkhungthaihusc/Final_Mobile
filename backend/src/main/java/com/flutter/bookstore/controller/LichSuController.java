package com.flutter.bookstore.controller;

import java.util.List;

import org.springframework.web.bind.annotation.*;

import com.flutter.bookstore.dto.LichSuItemDto;
import com.flutter.bookstore.service.LichSuService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/lichsu")
@CrossOrigin
@RequiredArgsConstructor
public class LichSuController {
    private final LichSuService lichSuService;

    @GetMapping("/{maKH}")
    public List<LichSuItemDto> layLichSu(@PathVariable Long maKH) {
        return lichSuService.layLichSu(maKH);
    }
}
