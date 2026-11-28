# IN4533-BT02-0024418363 – Hệ thống EduHub

- **Họ tên:** Trịnh Như Ý
- **MSSV:** 0024418363

Bài tập gồm ba phần: cơ sở dữ liệu PostgreSQL (thành viên, khoá học, phiếu đăng ký), thiết kế REST API cho `registrations` và kiểm thử API bằng ASP.NET Core Minimal API.

## Cấu trúc thư mục

```
IN4533-BT02-0024418363/
├── README.md
├── sql/
│   ├── 01-schema.sql
│   ├── 02-seed.sql
│   └── 03-queries.sql
├── docs/
│   ├── api.md
│   ├── requests.md
│   └── images/          (ảnh chụp màn hình)
└── src/                 (mã Minimal API, ASP.NET Core + Npgsql)
```

## Phần 1. Cơ sở dữ liệu PostgreSQL

### 1.1. Cài đặt PostgreSQL

- Cách cài: **cài trực tiếp PostgreSQL 18 trên Windows**, quản lý bằng công cụ đồ hoạ **pgAdmin 4**.
- Database sử dụng: `postgres`, user `postgres`, máy chủ `localhost`, cổng `5432`.
- Ảnh chụp màn hình kết nối thành công bằng pgAdmin:

![Kết nối PostgreSQL thành công](docs/images/01-ket-noi-postgres.png)

### Cách chạy các tệp SQL

Mở **Query Tool** của database `postgres` trong pgAdmin (chuột phải vào database, chọn Query Tool), mở từng tệp bằng nút Open File và nhấn **F5**, theo đúng thứ tự:

1. `sql/01-schema.sql`: xoá bảng cũ (nếu có) và tạo ba bảng `members`, `courses`, `registrations`.
2. `sql/02-seed.sql`: thêm 5 thành viên, 3 khoá học, 6 phiếu đăng ký (đủ ba trạng thái `pending`, `confirmed`, `cancelled`).
3. `sql/03-queries.sql`: ba truy vấn (a), (b), (c). Bôi đen từng truy vấn rồi nhấn F5 để xem kết quả riêng.

Hoặc dùng `psql`:

```bash
psql -h localhost -U postgres -d postgres -f sql/01-schema.sql
psql -h localhost -U postgres -d postgres -f sql/02-seed.sql
psql -h localhost -U postgres -d postgres -f sql/03-queries.sql
```

Chỉ chạy `02-seed.sql` một lần sau mỗi lần chạy `01-schema.sql`, vì cột `email` là `UNIQUE` nên chạy lại sẽ báo lỗi trùng.

## Phần 2. Thiết kế REST API

Bảng thiết kế bốn chức năng và JSON request/response mẫu (thành công `201` và lỗi trùng đăng ký `409` theo RFC 9457) nằm trong [`docs/api.md`](docs/api.md).

## Phần 3. Kiểm thử API

### 3.1. Lệnh curl

Bốn lệnh `curl` kèm mã trạng thái dự kiến nằm trong [`docs/requests.md`](docs/requests.md).

### 3.2. Cài đặt API (ASP.NET Core Minimal API + Npgsql)

Đã cài đặt ba endpoint:

| Method | URI | Chức năng |
|---|---|---|
| `GET` | `/api/v1/courses/{courseId}/registrations` | Danh sách đăng ký của một khoá học |
| `POST` | `/api/v1/courses/{courseId}/registrations` | Tạo đăng ký |
| `PATCH` | `/api/v1/courses/{courseId}/registrations/{registrationId}` | Xác nhận hoặc huỷ đăng ký (đổi `status`) |

Truy vấn dùng tham số (`@courseId`, `@memberId`, ...), không nối chuỗi vào câu SQL. Lỗi trả về theo Problem Details (`application/problem+json`).

### Cách chạy API

1. Hoàn tất Phần 1 (đã chạy `01-schema.sql` và `02-seed.sql`).
2. Mở `src/.../appsettings.json`, thay `DOI_MAT_KHAU_CUA_BAN` trong chuỗi kết nối bằng mật khẩu PostgreSQL của máy bạn (tệp nộp bài không chứa mật khẩu thật).
3. Chạy bằng Visual Studio (**Ctrl+F5**) hoặc dòng lệnh:
   ```bash
   cd src/<thư mục dự án>
   dotnet run
   ```
   API lắng nghe tại `http://localhost:5000`.
4. Gọi thử bằng trình duyệt (GET) hoặc `curl` trong `cmd` như trong `docs/requests.md`.

### Ảnh kết quả gọi thử

**GET danh sách đăng ký của khoá học 2 (trước khi thêm), trả về 3 phiếu:**

![GET](docs/images/02-api-get.png)

**POST tạo đăng ký, `201 Created`:**

![POST 201](docs/images/03-api-post-201.png)

**POST lần hai, trùng đăng ký, `409 Conflict` (Problem Details):**

![POST 409](docs/images/04-api-post-409.png)

**PATCH xác nhận phiếu 2, `200 OK`:**

![PATCH 200](docs/images/05-api-patch-200.png)

**GET lại sau khi thêm và xác nhận: có thêm phiếu id 7, phiếu id 2 đã `confirmed`:**

![GET sau khi thêm](docs/images/06-api-get-sau-khi-them.png)

**PATCH huỷ phiếu 6, `200 OK`:**

![PATCH huỷ 200](docs/images/07-api-cancel-200.png)
