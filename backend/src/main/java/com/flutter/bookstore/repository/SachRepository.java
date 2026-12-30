package com.flutter.bookstore.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.flutter.bookstore.entity.Sach;

public interface SachRepository extends JpaRepository<Sach, String> {

    @Query("""
            SELECT s FROM Sach s
            WHERE (:maLoai IS NULL OR :maLoai = '' OR s.maLoai = :maLoai)
              AND (
                :keyword IS NULL OR :keyword = ''
                OR LOWER(s.tenSach) LIKE LOWER(CONCAT('%', :keyword, '%'))
                OR LOWER(s.tacGia) LIKE LOWER(CONCAT('%', :keyword, '%'))
              )
            """)
    List<Sach> searchBooks(@Param("maLoai") String maLoai, @Param("keyword") String keyword);
}
