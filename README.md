# Taskboard · Quản lý công việc nhóm

Project cuối kỳ môn Cloud Computing (triển khai trên cụm Kubernetes 1 control plane + 2 worker trên Azure).

## Thành viên nhóm

| STT | Họ và tên | MSSV | Vai trò |
|---|---|---|---|
| 1 | Phú Đức Quý |23110322 |Trưởng nhóm |
| 2 | Hoàng Hiển Vinh |23110233 |Thành viên |
| 3 | Nguyễn Duy Khánh |23110182 |Thành viên |

## Sơ đồ kiến trúc & Công nghệ

![Kiến trúc hệ thống](docs/architecture.png)

- **Frontend:** React, Vite
- **Backend:** Node.js 24, Express
- **Database:** PostgreSQL (lưu trữ bền vững qua PersistentVolumeClaim trên Kubernetes; local dùng SQLite)
- **Cloud & Hạ tầng:** 3 máy ảo Azure (`cp`, `worker1`, `worker2`), Kubernetes (`kubeadm`), Caddy HTTPS Proxy (`https://beegun.site`)
- **Container & CI/CD:** Docker, Docker Hub, GitHub Actions

## Chạy local

Cần Node.js 24. PowerShell tại thư mục repository:

```powershell
npm.cmd ci
npm.cmd run admin:create -w backend
npm.cmd run dev
```

Mở http://127.0.0.1:5173. Lệnh admin:create hỏi tên/email/mật khẩu và chỉ tạo tài khoản quản trị đầu tiên; không có mật khẩu mặc định. Sau đó tạo các thành viên trong ứng dụng. Nếu đã có tài khoản, bỏ qua bước tạo admin. Trên Linux/macOS dùng npm thay npm.cmd.

## Chức năng

- Đăng nhập, đổi mật khẩu, vai trò quản trị/thành viên, khóa tài khoản.
- Tạo/sửa/xóa công việc, mô tả, phân công, hạn, ưu tiên và nhãn.
- Trạng thái Chưa làm / Đang làm / Hoàn thành; danh sách và Kanban.
- Bình luận, lịch sử thay đổi, tìm kiếm không dấu, bộ lọc, sắp xếp.
- Thống kê theo thành viên, nhận biết quá hạn và xuất CSV.

Mọi thành viên xem được dữ liệu nhóm. Người tạo, người phụ trách và admin được sửa; chỉ người tạo/admin được xóa. Quyền được kiểm tra ở backend.

## Kiểm thử

```powershell
npm.cmd test
npm.cmd run build
docker compose -p taskboard-team-test -f compose.test.yaml up --build --abort-on-container-exit --exit-code-from test
docker compose -p taskboard-team-test -f compose.test.yaml down
```

Local bỏ qua test PostgreSQL nếu không có TEST_DATABASE_URL; Docker và CI chạy đầy đủ trên database tạm. Không dùng database production để chạy test.

## Docker và triển khai

- [Kết quả kiểm thử sau triển khai (T1–T7)](docs/test-results.md)
- [Nâng cấp v2, tạo admin và ma trận quyền](docs/V2.md)
- [Docker và Docker Hub](docs/docker.md)
- [Kubernetes](k8s/DEPLOY.md)
- [HTTPS qua Caddy](k8s/https/README.md)
- [Bàn giao nhóm](docs/HANDOFF.md)

### Biến môi trường

Xem cấu hình mẫu tại [`.env.example`](.env.example) (không commit file `.env` chứa mật khẩu thật lên Git). Các biến chính:
- `POSTGRES_PASSWORD`: Mật khẩu kết nối PostgreSQL
- `IMAGE_PREFIX`: Prefix Docker Hub image
- `APP_VERSION`: Phiên bản ứng dụng (`v1`, `v2`, ...)
- `WEB_PORT`: Cổng web

### Xem log & Giám sát trên Kubernetes

```bash
kubectl logs -n midterm-app -l app=backend --tail=30
kubectl logs -n midterm-app -l app=caddy --tail=20
kubectl top nodes
kubectl top pods -n midterm-app
```

### Xóa tài nguyên Cloud sau khi chấm

Xóa toàn bộ Resource Group chứa 3 VM, disk, IP tĩnh và mạng trên Azure Portal hoặc bằng Azure CLI:

```bash
az group delete --name rg-cka-midterm --yes --no-wait
```

GitHub Actions CI chạy test/build. Workflow Publish Docker Images chạy thủ công, tạo tag sha-<commit>. scripts/deploy.sh chạy trên cp để cập nhật backend trước, frontend sau; scripts/rollback.sh quay về revision trước. Đọc hướng dẫn v2 trước khi chuyển từ bản công khai v1 sang bản có đăng nhập.

SQLite local ở backend/data/tasks.db; Compose/Kubernetes dùng PostgreSQL chung. Migration giữ dữ liệu cũ, không tự chuyển SQLite sang PostgreSQL. Sao lưu PostgreSQL trước nâng cấp. Không commit .env, private key, kubeconfig hoặc backup DB.

## API

/live và /health, /api/health công khai để kiểm tra sức khỏe. Các API còn lại yêu cầu cookie phiên (ngoại trừ POST /api/auth/login). Mọi yêu cầu POST/PATCH/DELETE cần header X-Taskboard-Request: 1.

| Method | Endpoint | Mục đích |
|---|---|---|
| POST | /api/auth/login, /api/auth/logout | Đăng nhập/đăng xuất |
| GET | /api/auth/me | Tài khoản hiện tại |
| POST | /api/auth/password | Đổi mật khẩu và thu hồi phiên |
| GET, POST | /api/users | Danh sách / tạo thành viên (admin) |
| PATCH | /api/users/:id | Vai trò / khóa tài khoản (admin) |
| GET, POST | /api/tasks | Danh sách / tạo công việc |
| GET, PATCH, DELETE | /api/tasks/:id | Chi tiết / cập nhật / xóa |
| POST | /api/tasks/:id/comments | Bình luận |

Một nhóm dùng chung dữ liệu; chưa có upload file, gửi email hoặc realtime. PostgreSQL chỉ có một replica trên cp, không phải database HA.
