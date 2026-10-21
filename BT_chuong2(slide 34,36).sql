CREATE TABLE members (
  id        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email     VARCHAR(150) NOT NULL UNIQUE,
  joined_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE courses (
  id       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title    VARCHAR(200) NOT NULL,
  capacity INT NOT NULL CHECK (capacity > 0)
);

CREATE TABLE registrations (
id         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,   
member_id  INT NOT NULL REFERENCES members(id),   
course_id  INT NOT NULL REFERENCES courses(id),   
status     VARCHAR(20) NOT NULL DEFAULT 'pending',  
registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
UNIQUE (member_id, course_id)
);
CREATE INDEX ix_reg_course ON registrations (course_id);

INSERT INTO members (full_name, email) VALUES
  ('Nguyễn An', 'an@dthu.edu.vn'),
  ('Trần Bình', 'binh@dthu.edu.vn'),
  ('Lê Chi',    'chi@dthu.edu.vn');
INSERT INTO courses (title, capacity) VALUES
  ('Lập trình Web', 2), ('Cơ sở dữ liệu', 40);
INSERT INTO registrations (member_id, course_id)
  VALUES (1, 1), (1, 2), (2, 1);
  
UPDATE registrations SET status = 'confirmed' WHERE id = 1;
DELETE FROM registrations WHERE id = 3
RETURNING id, member_id;

SELECT id, full_name, email
FROM members
WHERE email LIKE '%@dthu.edu.vn'
  AND joined_at >= '2026-09-01'
ORDER BY joined_at DESC
LIMIT 10;

SELECT m.full_name, c.title, r.status
FROM registrations r
JOIN members m ON m.id = r.member_id
JOIN courses c ON c.id = r.course_id
ORDER BY m.full_name;

SELECT m.full_name
FROM members m
LEFT JOIN registrations r ON r.member_id = m.id
WHERE r.id IS NULL; 

SELECT c.title,
       COUNT(r.id)              AS so_dang_ky,
       c.capacity - COUNT(r.id) AS con_lai
FROM courses c
LEFT JOIN registrations r ON r.course_id = c.id
GROUP BY c.id, c.title, c.capacity
HAVING COUNT(r.id) < c.capacity;

BEGIN;
DELETE FROM registrations
 WHERE member_id = 2 AND course_id = 1;
INSERT INTO registrations (member_id, course_id)
 VALUES (2, 2);
COMMIT; 

BEGIN;
SELECT capacity FROM courses WHERE id = 2 FOR UPDATE; 
INSERT INTO registrations (member_id, course_id)
SELECT 3, 2
WHERE (SELECT COUNT(*)
         FROM registrations
        WHERE course_id = 2 AND status <> 'cancelled')
    < (SELECT capacity FROM courses WHERE id = 2);
COMMIT;

CREATE INDEX ix_reg_member ON registrations (member_id);
EXPLAIN ANALYZE
SELECT * FROM registrations WHERE member_id = 1;
--Hai người giành chỗ cuối: vì sao cần cô lập
BEGIN;

SELECT capacity FROM courses WHERE id = 2 FOR UPDATE;

INSERT INTO registrations (member_id, course_id)
SELECT 3, 2
WHERE (SELECT COUNT(*) FROM registrations
        WHERE course_id = 2 AND status <> 'cancelled')
    < (SELECT capacity FROM courses WHERE id = 2);

COMMIT;
--Câu 1: liệt kê các khóa học Nguyễn An đã đăng ký
SELECT c.title
FROM registrations r
JOIN members m ON m.id = r.member_id
JOIN courses c ON c.id = r.course_id
WHERE m.full_name = 'Nguyễn An';
--Câu 2: đếm số thành viên của mỗi khóa, khóa nhiều người nhất đứng đầu
SELECT c.title,
       COUNT(r.id) AS so_thanh_vien
FROM courses c
LEFT JOIN registrations r ON r.course_id = c.id
GROUP BY c.id, c.title
ORDER BY so_thanh_vien DESC;
--Câu 3: chuyển Lê Chi vào khoá “Cơ sở dữ liệu” bằng một transaction
BEGIN;

INSERT INTO registrations (member_id, course_id)
SELECT m.id, c.id
FROM members m, courses c
WHERE m.full_name = 'Lê Chi'
  AND c.title = 'Cơ sở dữ liệu';

COMMIT;

