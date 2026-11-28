# EduHub – Phần 1: Cơ sở dữ liệu PostgreSQL

## 1.1. Cài đặt PostgreSQL

Cách cài đặt đã chọn: **Docker** (có thể thay bằng cài trực tiếp hoặc dịch vụ trực tuyến).

```bash
docker run --name eduhub-pg -e POSTGRES_PASSWORD=secret -e POSTGRES_DB=eduhub \
  -p 5432:5432 -d postgres:16
```

Kết nối bằng `psql`:

```bash
docker exec -it eduhub-pg psql -U postgres -d eduhub
# hoặc từ máy host:
psql -h localhost -U postgres -d eduhub
```

Ảnh chụp màn hình kết nối thành công: `docs/psql-connected.png`

![Kết nối thành công](docs/psql-connected.png)

## Chạy các tệp SQL

```bash
psql -h localhost -U postgres -d eduhub -f sql/01-schema.sql
psql -h localhost -U postgres -d eduhub -f sql/02-seed.sql
psql -h localhost -U postgres -d eduhub -f sql/03-queries.sql
```

## Cấu trúc

- `sql/01-schema.sql`: tạo bảng `members`, `courses`, `registrations`
- `sql/02-seed.sql`: 5 thành viên, 3 khoá học, 6 phiếu đăng ký
- `sql/03-queries.sql`: ba truy vấn (a), (b), (c)
