package com.flutter.bookstore.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import com.flutter.bookstore.entity.Sach;

public interface SachRepository extends JpaRepository<Sach, String> {
}