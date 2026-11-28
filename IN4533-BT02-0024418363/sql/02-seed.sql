-- sql/02-seed.sql : dữ liệu mẫu (5 thành viên, 3 khoá học, 6 phiếu đăng ký)
INSERT INTO members (full_name, email) VALUES
  ('Nguyễn Văn An',  'an.nguyen@example.com'),
  ('Trần Thị Bình',  'binh.tran@example.com'),
  ('Lê Hoàng Cường', 'cuong.le@example.com'),
  ('Phạm Minh Dũng', 'dung.pham@example.com'),
  ('Võ Thị Em',      'em.vo@example.com');      -- chưa đăng ký khoá nào

INSERT INTO courses (title, capacity) VALUES
  ('Cơ sở dữ liệu PostgreSQL', 30),
  ('Lập trình Python',         25),
  ('Thiết kế Web',             20);             -- chưa có phiếu nào

-- Có đủ 3 trạng thái: pending, confirmed, cancelled
INSERT INTO registrations (member_id, course_id, status) VALUES
  (1, 1, 'confirmed'),
  (1, 2, 'pending'),
  (2, 1, 'confirmed'),
  (2, 2, 'cancelled'),
  (3, 1, 'pending'),
  (4, 2, 'confirmed');

SELECT * FROM members;
SELECT * FROM courses;
SELECT * FROM registrations;