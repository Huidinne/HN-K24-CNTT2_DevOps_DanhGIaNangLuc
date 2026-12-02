# Bài làm DevOps – ShopLite

Họ tên: Dinh Quang Huy
Mã sinh viên: HN-PTIT-006
Lớp: HN-K24-CNTT2
Repository: https://github.com/Huidinne/HN-K24-CNTT2_DevOps_DanhGIaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose -f junior/docker-compose.yml up -d --build` báo không tìm thấy thư mục build context `junior/app` | Đường dẫn `build: ./app` trong `junior/docker-compose.yml` được tính tương đối theo thư mục `junior/` thay vì gốc repo | Đổi thành `build: ../app` | `docker compose -f junior/docker-compose.yml up -d --build` |
| 2 | `api` không kết nối được tới PostgreSQL (`Connection refused` / không phân giải tên `postgres` trong `docker compose logs api`) | `postgres` chỉ nối network `data`, `api` chỉ nối network `backend`; đồng thời `DB_PORT` đặt sai là `5433` trong khi PostgreSQL nghe cổng `5432` | Cho `api` tham gia cả `data` và `backend`; sửa `DB_PORT: "5432"` | `curl -i http://localhost:8090/actuator/health` trả `status: UP` và `db.status: UP` |
| 3 | Truy cập `http://localhost:8090` bị từ chối / rớt kết nối (`curl` không nhận phản hồi HTTP) | `gateway` map cổng `"8090:8080"` nhưng `junior/nginx/default.conf` cấu hình `listen 80;` | Sửa port mapping của `gateway` thành `"8090:80"` | `curl -i http://localhost:8090/api/products` trả HTTP `200` |
| 4 | Khởi động lần đầu trên volume trống dễ lỗi kết nối DB; `ps` không hiển thị trạng thái `healthy`; chưa giới hạn RAM và restart policy | `depends_on: - postgres` chỉ đợi container khởi chạy chứ chưa đợi DB sẵn sàng; thiếu `healthcheck`, `restart`, `mem_limit` | Thêm `healthcheck` cho `postgres` (`pg_isready`) và `api` (`wget /actuator/health`), dùng `condition: service_healthy`, thêm `restart: unless-stopped` cho 3 dịch vụ và `mem_limit: 512m` cho `api` | `docker compose -f junior/docker-compose.yml ps` (cả hai `healthy`); `docker inspect` `shoplite-csv-api-1` cho `RestartCount=0`, `Memory=536870912` |

### Pipeline phát hành (release.yml): lỗi đã sửa

- Sửa `runs-on: ubuntu-lastest` thành `ubuntu-latest`.
- Thêm `working-directory: app` (và `cache: gradle` trong `setup-java`) để `./gradlew test` chạy đúng trong thư mục `app/`.
- Tách job `test` và `image` (`needs: test`) để chỉ build và push image khi test xanh.
- Thêm `permissions: contents: read` và `packages: write` để `GITHUB_TOKEN` đủ quyền đẩy image lên GHCR.
- Sửa `registry: ghcr.com` thành `ghcr.io`.
- Sửa `file: Dockerfile` thành `./app/Dockerfile`.
- Chuẩn hoá `${{ github.repository_owner }}` thành chữ thường (`tr '[:upper:]' '[:lower:]'`) để tên image `ghcr.io/<owner>/shoplite-api` hợp lệ chuẩn Docker/OCI.
- Truyền `build-args: APP_VERSION=${{ github.ref_name }}` để `GET /api/version` trả đúng tên tag phát hành, và gắn thêm tag `latest`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Chẩn đoán các lỗi trong `junior/docker-compose.yml` và `junior/nginx/default.conf`, bổ sung healthcheck và phần nâng cao | Chỉ ra 4 lỗi (`build: ./app`, lệch network `data`/`backend`, `DB_PORT: 5433`, port gateway `8090:8080`), gợi ý healthcheck `pg_isready` và `wget` cho `api`, `condition: service_healthy`, `restart: unless-stopped`, `mem_limit: 512m` | Giữ các sửa lỗi và `condition: service_healthy`; kiểm chứng thực tế bằng `docker compose -f junior/docker-compose.yml up -d --build` trên volume trống xác nhận `RestartCount=0`, `Memory=536870912`, proxy `:8090` trả `200` và `db: UP` |
| 2 | Tìm và sửa lỗi trong `.github/workflows/release.yml` để push GHCR với tag `deploy-*`, `latest`, và `/api/version` đúng tên tag | Chỉ ra lỗi `ubuntu-lastest`, thiếu `working-directory: app`, `ghcr.com`, `file: Dockerfile`, thiếu `packages: write`, cần lowercase `repository_owner`, tách job `needs: test` và truyền `APP_VERSION` qua `build-args` | Giữ toàn bộ vì phù hợp với `app/Dockerfile` (`ARG APP_VERSION`) và quy định tên image chữ thường của GHCR; đã kiểm chứng `--build-arg APP_VERSION=deploy-1` trả đúng `{"version":"deploy-1"}` |
