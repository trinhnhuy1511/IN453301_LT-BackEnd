# EduHub – Kiểm thử API bằng curl

Điều kiện: đã chạy `sql/01-schema.sql` và `sql/02-seed.sql`, và API đang chạy tại `http://localhost:5000` (xem `README.md`, mục chạy API).

Dữ liệu mẫu liên quan: khoá học 2 có 3 phiếu (id 2 `pending`, id 4 `cancelled`, id 6 `confirmed`); thành viên 3 chưa đăng ký khoá học 2.

## 1. Xem danh sách đăng ký của một khoá học

```bash
curl -i http://localhost:5000/api/v1/courses/2/registrations
```

Mã dự kiến: **200 OK** (danh sách JSON). Khoá học không tồn tại (ví dụ `/courses/99/registrations`): **404 Not Found**.

## 2. Tạo đăng ký

```bash
curl -i -X POST http://localhost:5000/api/v1/courses/2/registrations \
  -H "Content-Type: application/json" -d '{"memberId": 3}'
```

Mã dự kiến: **201 Created** kèm header `Location`, `status` là `pending`. Chạy lại đúng lệnh này lần hai: **409 Conflict** (`application/problem+json`, trùng đăng ký). Thiếu `memberId`: **400 Bad Request**. `memberId` không tồn tại: **404 Not Found**.

## 3. Xác nhận đăng ký

```bash
curl -i -X PATCH http://localhost:5000/api/v1/courses/2/registrations/2 \
  -H "Content-Type: application/json" -d '{"status": "confirmed"}'
```

Mã dự kiến: **200 OK**, `status` là `confirmed`. Phiếu đã `cancelled` (id 4): **409 Conflict**. Phiếu không tồn tại: **404 Not Found**. `status` sai giá trị: **400 Bad Request**.

## 4. Huỷ đăng ký

```bash
curl -i -X PATCH http://localhost:5000/api/v1/courses/2/registrations/6 \
  -H "Content-Type: application/json" -d '{"status": "cancelled"}'
```

Mã dự kiến: **200 OK**, `status` là `cancelled`. Huỷ lại lần nữa: **409 Conflict**.

## Tóm tắt

| # | Lệnh | Mã dự kiến |
|---|---|---|
| 1 | `GET /api/v1/courses/2/registrations` | 200 |
| 2 | `POST /api/v1/courses/2/registrations` | 201 (trùng: 409) |
| 3 | `PATCH /api/v1/courses/2/registrations/2` → confirmed | 200 |
| 4 | `PATCH /api/v1/courses/2/registrations/6` → cancelled | 200 |

## Lưu ý khi chạy trên Windows

- **PowerShell**: dùng `curl.exe` (không phải `curl`, vì `curl` là bí danh của `Invoke-WebRequest`), và viết JSON trên một dòng với dấu `\"`, ví dụ:
  `curl.exe -i -X POST http://localhost:5000/api/v1/courses/2/registrations -H "Content-Type: application/json" -d "{\"memberId\": 3}"`
- **cmd**: cách viết giống PowerShell ở trên, nhưng ký tự xuống dòng là `^` thay vì `\`.
- Chạy lại lệnh 2 và 3 sau khi đã chạy một lần sẽ cho kết quả khác. Muốn thử lại từ đầu, chạy lại `01-schema.sql` rồi `02-seed.sql`.
