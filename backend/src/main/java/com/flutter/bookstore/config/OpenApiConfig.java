package com.flutter.bookstore.config;

import java.util.List;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import io.swagger.v3.oas.models.servers.Server;

@Configuration
public class OpenApiConfig {

    private static final String BEARER_SCHEME = "bearerAuth";

    @Bean
    public OpenAPI bookstoreOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("Bookstore API - Góc Sách")
                        .version("1.0")
                        .description("""
                                Tài liệu API kết nối Flutter Frontend.
                                - Các API **không có ổ khóa** là public.
                                - Các API **có ổ khóa** cần JWT: gọi `POST /api/auth/login` (hoặc `/register`), copy `data.token`, bấm nút **Authorize** ở góc phải và dán vào.
                                """))
                .servers(List.of(new Server().url("http://localhost:8080").description("Local Backend")))
                .addSecurityItem(new SecurityRequirement().addList(BEARER_SCHEME))
                .components(new Components().addSecuritySchemes(
                        BEARER_SCHEME,
                        new SecurityScheme()
                                .name(BEARER_SCHEME)
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")
                                .description("Chỉ dán chuỗi JWT token (không cần gõ chữ Bearer)")));
    }
}
