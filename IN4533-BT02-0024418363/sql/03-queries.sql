-- sql/03-queries.sql : ba truy vấn theo yêu cầu

-- (a) Họ tên thành viên và tên khoá học của các phiếu confirmed, sắp xếp theo họ tên
SELECT m.full_name, c.title
FROM registrations r
JOIN members m ON m.id = r.member_id
JOIN courses c ON c.id = r.course_id
WHERE r.status = 'confirmed'
ORDER BY m.full_name;

-- (b) Số phiếu đăng ký của từng khoá học, kể cả khoá chưa có phiếu nào
SELECT c.title, COUNT(r.id) AS so_dang_ky
FROM courses c
LEFT JOIN registrations r ON r.course_id = c.id
GROUP BY c.id, c.title;
-- Vì sao dùng LEFT JOIN mà không dùng JOIN? Vì JOIN (INNER JOIN) chỉ giữ các dòng
-- có phiếu khớp, nên khoá chưa có phiếu nào sẽ biến mất khỏi kết quả. LEFT JOIN giữ
-- mọi khoá học bên trái; khoá không có phiếu có r.id = NULL nên COUNT(r.id) = 0.

-- (c) Các thành viên chưa đăng ký khoá nào
SELECT m.id, m.full_name, m.email
FROM members m
LEFT JOIN registrations r ON r.member_id = m.id
WHERE r.id IS NULL;