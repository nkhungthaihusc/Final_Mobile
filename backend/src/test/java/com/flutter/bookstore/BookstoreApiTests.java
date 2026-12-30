package com.flutter.bookstore;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import com.flutter.bookstore.entity.Loai;
import com.flutter.bookstore.entity.Sach;
import com.flutter.bookstore.repository.ChiTietHoaDonRepository;
import com.flutter.bookstore.repository.HoaDonRepository;
import com.flutter.bookstore.repository.KhachHangRepository;
import com.flutter.bookstore.repository.LoaiRepository;
import com.flutter.bookstore.repository.SachRepository;

@SpringBootTest
class BookstoreApiTests {

    @Autowired
    private WebApplicationContext context;

    @Autowired
    private KhachHangRepository khachHangRepo;

    @Autowired
    private LoaiRepository loaiRepo;

    @Autowired
    private SachRepository sachRepo;

    @Autowired
    private ChiTietHoaDonRepository chiTietHoaDonRepo;

    @Autowired
    private HoaDonRepository hoaDonRepo;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.webAppContextSetup(context)
                .apply(springSecurity())
                .build();
        chiTietHoaDonRepo.deleteAll();
        hoaDonRepo.deleteAll();
        khachHangRepo.deleteAll();
        sachRepo.deleteAll();
        loaiRepo.deleteAll();
    }

    @Test
    void publicBooksAndCategoriesWorkWithoutToken() throws Exception {
        loaiRepo.save(new Loai("van-hoc", "Văn học"));
        sachRepo.save(new Sach("S01", "Mắt biếc", 10L, 110000L, "van-hoc", "1", "", null, "Nguyễn Nhật Ánh"));

        mockMvc.perform(get("/api/loai"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data[0].maLoai").value("van-hoc"));

        mockMvc.perform(get("/api/sach").param("search", "biếc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data[0].maSach").value("S01"));

        mockMvc.perform(get("/api/sach/S01"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.tenSach").value("Mắt biếc"));
    }

    @Test
    void authRegisterLoginMeAndProtectedRoutesWorkWithJwt() throws Exception {
        // Protected endpoint rejects missing token
        mockMvc.perform(get("/api/auth/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // Register creates user and returns JWT
        String registerJson = """
                {
                  "hoten": "Test User",
                  "diachi": "Huế",
                  "sodt": "0912345678",
                  "email": "test@example.com",
                  "tendn": "testuser",
                  "pass": "password123"
                }
                """;
        mockMvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.token").isNotEmpty())
                .andExpect(jsonPath("$.data.user.tendn").value("testuser"))
                .andExpect(jsonPath("$.data.user.pass").doesNotExist());

        // Wrong password returns 401
        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"tendn\":\"testuser\",\"pass\":\"wrongpass\"}"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // Valid login returns JWT
        MvcResult loginResult = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"tendn\":\"testuser\",\"pass\":\"password123\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.token").isNotEmpty())
                .andReturn();

        String responseBody = loginResult.getResponse().getContentAsString();
        String token = extractJsonString(responseBody, "token");
        Long makh = khachHangRepo.findByTendn("testuser").orElseThrow().getMakh();

        // /me succeeds with Bearer token
        mockMvc.perform(get("/api/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.makh").value(makh))
                .andExpect(jsonPath("$.data.tendn").value("testuser"));

        // Cart rejects another user's makh with 403, allows own makh with 200
        mockMvc.perform(get("/api/giohang/" + (makh + 999))
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/giohang/" + makh)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data").isArray());

        // Cart mutations return ApiResponse<Void>
        loaiRepo.save(new Loai("van-hoc", "Văn học"));
        sachRepo.save(new Sach("S01", "Mắt biếc", 10L, 110000L, "van-hoc", "1", "", null, "Nguyễn Nhật Ánh"));

        mockMvc.perform(post("/api/giohang/them")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"makh\":" + makh + ",\"masach\":\"S01\",\"soluong\":1}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").isNotEmpty());

        Long machitiethd = chiTietHoaDonRepo.findAll().get(0).getMaChiTietHD();

        mockMvc.perform(put("/api/giohang/" + machitiethd)
                        .header("Authorization", "Bearer " + token)
                        .param("soluong", "2"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Đã cập nhật số lượng"));

        mockMvc.perform(post("/api/giohang/thanhtoan")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"makh\":" + makh + ",\"dsMaChiTiet\":[" + machitiethd + "]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Thanh toán thành công"));

        // History list returns ApiResponse<List<LichSuItemDto>>
        mockMvc.perform(get("/api/lichsu/" + makh)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data[0].tenSach").value("Mắt biếc"));

        // History latest order returns 200 wrapped in ApiResponse
        mockMvc.perform(get("/api/lichsu/" + makh + "/moi-nhat")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.itemCount").value(2));

        // Add another item to test DELETE endpoints
        mockMvc.perform(post("/api/giohang/them")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"makh\":" + makh + ",\"masach\":\"S01\",\"soluong\":1}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true));

        Long secondItemId = chiTietHoaDonRepo.findAll().stream()
                .filter(ct -> Boolean.FALSE.equals(ct.getDaMua()))
                .findFirst()
                .orElseThrow()
                .getMaChiTietHD();

        mockMvc.perform(delete("/api/giohang/" + secondItemId)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Đã xóa sản phẩm khỏi giỏ hàng"));

        mockMvc.perform(delete("/api/giohang/xoa-tat-ca/" + makh)
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Đã xóa toàn bộ giỏ hàng"));
    }

    @Test
    void openApiDocsExposeSwaggerSchemaAndBearerAuth() throws Exception {
        mockMvc.perform(get("/v3/api-docs"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.info.title").value("Bookstore API - Góc Sách"))
                .andExpect(jsonPath("$.components.securitySchemes.bearerAuth.type").value("http"))
                .andExpect(jsonPath("$.components.securitySchemes.bearerAuth.bearerFormat").value("JWT"))
                .andExpect(jsonPath("$.paths['/api/auth/login']").exists())
                .andExpect(jsonPath("$.paths['/api/sach']").exists())
                .andExpect(jsonPath("$.paths['/api/loai']").exists())
                .andExpect(jsonPath("$.paths['/api/giohang/{makh}']").exists())
                .andExpect(jsonPath("$.paths['/api/lichsu/{maKH}/moi-nhat']").exists());
    }

    private String extractJsonString(String json, String key) {
        String marker = "\"" + key + "\":\"";
        int start = json.indexOf(marker) + marker.length();
        int end = json.indexOf('"', start);
        return json.substring(start, end);
    }
}
