# EduHub – Thiết kế REST API cho `registrations`

Quy ước chung:

- Tiền tố phiên bản: `/api/v1`.
- URI chỉ dùng **danh từ số nhiều** (`courses`, `registrations`), không chứa động từ. Hành động được thể hiện bằng phương thức HTTP.
- Phiếu đăng ký là tài nguyên con của khoá học: `/courses/{courseId}/registrations`.
- Lỗi trả về theo định dạng Problem Details (RFC 9457), `Content-Type: application/problem+json`.
- Xác nhận và huỷ không xoá dữ liệu mà chỉ đổi cột `status`, nên dùng `PATCH` trên tài nguyên phiếu đăng ký thay vì `DELETE`.

## 2.1. Bảng thiết kế

| Chức năng | Method | URI | Mã thành công | Các mã lỗi có thể gặp |
|---|---|---|---|---|
| Xem danh sách đăng ký của một khoá học | `GET` | `/api/v1/courses/{courseId}/registrations` | `200 OK` | `400` tham số lọc không hợp lệ (ví dụ `?status=abc`); `404` không tìm thấy khoá học |
| Tạo đăng ký | `POST` | `/api/v1/courses/{courseId}/registrations` | `201 Created` (kèm header `Location`) | `400` thiếu hoặc sai `memberId`; `404` không tìm thấy khoá học hoặc thành viên; `409` thành viên đã đăng ký khoá này (trùng) hoặc khoá học đã đủ chỗ |
| Xác nhận đăng ký | `PATCH` | `/api/v1/courses/{courseId}/registrations/{registrationId}` với body `{ "status": "confirmed" }` | `200 OK` | `400` giá trị `status` không hợp lệ; `404` không tìm thấy phiếu; `409` chuyển trạng thái không hợp lệ (ví dụ phiếu đã `cancelled`) |
| Huỷ đăng ký | `PATCH` | `/api/v1/courses/{courseId}/registrations/{registrationId}` với body `{ "status": "cancelled" }` | `200 OK` | `400` giá trị `status` không hợp lệ; `404` không tìm thấy phiếu; `409` phiếu đã được huỷ trước đó |

Ghi chú: các API có thể thêm `401 Unauthorized` và `403 Forbidden` nếu hệ thống có xác thực và phân quyền.

## 2.2. Request và response mẫu cho chức năng tạo đăng ký

### Request

```http
POST /api/v1/courses/2/registrations
Content-Type: application/json

{ "memberId": 3 }
```

### Response thành công

```http
HTTP/1.1 201 Created
Location: /api/v1/courses/2/registrations/7
Content-Type: application/json

{
  "id": 7,
  "memberId": 3,
  "courseId": 2,
  "status": "pending"
}
```

### Response lỗi – trùng đăng ký (Problem Details, RFC 9457)

Thành viên có `id = 3` đã có phiếu cho khoá học `id = 2`, vi phạm ràng buộc `UNIQUE (member_id, course_id)`.

```http
HTTP/1.1 409 Conflict
Content-Type: application/problem+json

{
  "type": "https://eduhub.example.com/problems/duplicate-registration",
  "title": "Duplicate registration",
  "status": 409,
  "detail": "Thành viên 3 đã đăng ký khoá học 2. Mỗi thành viên chỉ được đăng ký một khoá học một lần.",
  "instance": "/api/v1/courses/2/registrations"
}
```

Ý nghĩa các trường: `type` là URI định danh loại lỗi, `title` là tóm tắt ngắn gọn cố định theo loại lỗi, `status` trùng với mã HTTP, `detail` mô tả cụ thể lần lỗi này, `instance` là URI của yêu cầu gây ra lỗi.
