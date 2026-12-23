# Kết quả kiểm thử sau triển khai (Taskboard V2)

- **URL công khai:** `https://beegun.site`
- **Môi trường triển khai:** Kubernetes Cluster trên Azure (3 VMs: `cp`, `worker1`, `worker2`, Namespace: `midterm-app`)
- **Database:** PostgreSQL (lưu trữ bền vững qua PVC)

## 1. Bảng kết quả kiểm thử chức năng & vận hành (T1 – T7)

| Mã | Tình huống kiểm thử | Cách thực hiện | Kết quả mong đợi | Kết quả thực tế | Minh chứng |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T1** | Mở URL công khai | Truy cập `https://beegun.site` trên trình duyệt. | Trang web hiển thị giao diện đăng nhập bình thường qua HTTPS. | **Đạt** | [trinh_duyet.png](../bang_chung/trinh_duyet.png) |
| **T2** | Đăng nhập tài khoản | Đăng nhập bằng tài khoản Admin và Member. | Đăng nhập thành công, nhận cookie phiên (`HttpOnly`, `SameSite=Lax`, `Secure`), truy cập đúng chức năng theo vai trò. | **Đạt** | [dang_nhap.png](../bang_chung/dang_nhap.png) |
| **T3** | Thêm, sửa, xóa công việc | Tạo task mới, cập nhật tiêu đề/trạng thái/người phụ trách, lọc theo trạng thái và xóa task. | Dữ liệu thay đổi đúng trên giao diện và lưu bền vững trong PostgreSQL. | **Đạt** | [tao_cong_viec.png](../bang_chung/tao_cong_viec.png), [cap_nhat_va_xoa.png](../bang_chung/cap_nhat_va_xoa.png), [du_lieu_dtb.png](../bang_chung/du_lieu_dtb.png) |
| **T4** | Khởi động lại ứng dụng | Chạy `kubectl rollout restart deployment -n midterm-app` cho backend/postgres, sau đó tải lại trang. | Dữ liệu công việc và tài khoản vẫn còn nguyên vẹn. | **Đạt** | [restart.png](../bang_chung/restart.png) |
| **T5** | Gọi endpoint `/health` | Truy cập `https://beegun.site/api/health` (hoặc kiểm tra qua `curl`). | Trả về HTTP `200 OK` và trạng thái hợp lệ. | **Đạt** | [api_health.png](../bang_chung/api_health.png) |
| **T6** | Gửi dữ liệu không hợp lệ | Đăng nhập sai mật khẩu, tạo task với tiêu đề rỗng hoặc quá dài, hoặc Member tự ý xóa task không thuộc quyền. | API trả về mã lỗi phù hợp (`400`/`401`/`403`), ứng dụng không bị dừng (crash). | **Đạt** | [dang_nhap_sai.png](../bang_chung/dang_nhap_sai.png) |
| **T7** | Xem log ứng dụng | Chạy `kubectl logs -n midterm-app -l app=backend --tail=30`. | Hiển thị log các request và lỗi thử nghiệm (nếu có). | **Đạt** | [backend_logs.png](../bang_chung/backend_logs.png) |

## 2. Kiểm thử tự động (CI / Local)

- **Unit & Integration Tests:** `npm test` (kiểm thử xác thực, phân quyền, CRUD, session, rate limit trên cả SQLite và PostgreSQL).
- **Docker Compose Test:** `docker compose -p taskboard-team-test -f compose.test.yaml up --build --abort-on-container-exit --exit-code-from test`.

## 3. Ghi chú minh chứng
- Ảnh chụp màn hình cho từng tình huống (T1–T7) và log `kubectl logs` được đính kèm trong **Báo cáo PDF**.
