# Bàn giao nhóm (Cập nhật trạng thái ổn định)

## Trạng thái hiện tại

- **URL công khai:** `https://beegun.site` (HTTPS hoạt động ổn định qua Caddy).
- **Phiên bản:** Taskboard V2 — đã triển khai đầy đủ xác thực, phân quyền Admin/Member, CRUD công việc, bình luận, lịch sử, Kanban, thống kê và xuất CSV. Hướng dẫn chi tiết xem tại [V2.md](V2.md).
- **Hạ tầng Azure & Kubernetes:** Cụm 3 máy ảo (`cp`, `worker1`, `worker2`) trạng thái `Ready`; Namespace `midterm-app` chạy `frontend` (2 replicas), `backend` (2 replicas), `caddy`, và `postgres` (1 replica + PVC lưu trữ bền vững).
- **Kiểm thử sau triển khai:** Đã kiểm thử và lưu minh chứng đầy đủ **T1–T7** tại [test-results.md](test-results.md) và thư mục `bang_chung/`.

## Phát triển và kiểm thử

- Cần **Node.js 24**. Chạy local: `npm ci`, `npm test`, `npm run build`, `npm run dev`.
- Dùng Docker: copy `.env.example` thành `.env` và đặt mật khẩu riêng (xem [docker.md](docker.md)).
- Triển khai Kubernetes: xem [k8s/DEPLOY.md](../k8s/DEPLOY.md) và [k8s/https/README.md](../k8s/https/README.md).

## Việc còn lại trước khi nộp

- Điền thông tin thành viên nhóm trong [README.md](../README.md) và gắn Git tag phiên bản nộp chấm.
- Hoàn thiện **Báo cáo PDF (10–20 trang)**, **Slide thuyết trình**, **Video demo (5–7 phút)** và **Bảng phân công**.
- Chụp ảnh **Budget Alert / theo dõi chi phí** trên Azure Portal.

## Lưu ý vận hành & bảo mật

- Không commit `.env`, SSH private key, `kubeconfig` hoặc backup DB lên Git.
- Không xóa VM/ổ đĩa/PV trước khi chấm xong. Sau khi chấm xong, xóa Resource Group `rg-cka-midterm` để tránh phát sinh chi phí.
