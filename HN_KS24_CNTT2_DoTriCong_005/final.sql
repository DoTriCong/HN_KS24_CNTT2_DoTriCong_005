create database final;
use final;
CREATE TABLE Students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    balance DECIMAL(15,2) DEFAULT 0 CHECK (balance >= 0)
);

CREATE TABLE Student_Profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNIQUE,
    address VARCHAR(200),
    education_level VARCHAR(50) CHECK (education_level IN ('High School','College','University','Master','PhD')),
    bio TEXT,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

CREATE TABLE Courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(15,2) CHECK (price >= 0),
    duration INT CHECK (duration > 0),
    courses_status VARCHAR(20) CHECK (courses_status IN ('Active','Inactive'))
);

CREATE TABLE Enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enrollment_date DATE ,
    enrollment_status VARCHAR(20) CHECK (enrollment_status IN ('Active','Pending','Cancelled')),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    enrollment_id INT,
    amount DECIMAL(15,2) CHECK (amount > 0),
    payment_date DATE ,
    payment_method VARCHAR(50) CHECK (payment_method IN ('Credit Card','Banking','Wallet','Voucher','Bank Transfer')),
    FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id)
);

-- Viết script INSERT tối thiểu 5 bản ghi mẫu cho mỗi bảng

-- Insert Students
INSERT INTO Students (full_name, email, phone, balance) VALUES
('Nguyễn Văn A', 'anv@gmail.com', '9011111111', 5000000),
('Trần Thị B', 'btt@yahoo.com', '922222222', 0),
('Lê Văn C', 'cle@gmail.com', '93333333', 1200000),
('Phạm Thị D', 'dpham@hotmail.com', '933333333', 200000),
('Hoàng Văn E', 'ehoang@gmail.com', '944444444', 10000000);

INSERT INTO Student_Profiles (student_id, address, education_level, bio) VALUES
(1, 'Ha Noi', 'University', 'Yeu thich lap trinh'),
(2, 'Da Nang', 'High School', 'Muon hoc thiet ke'),
(3, 'HCM', 'Master', 'Chuyen gia du lieu'),
(4, 'Can Tho', 'College', 'Nguoi moi bat dau'),
(5, 'Hai Phong', 'PhD', 'Nghien cuu sinh');

INSERT INTO Courses (course_name, price, duration, courses_status) VALUES
('Fullstack Java', 2000000, 40, 'Active'),
('Python for Data Science', 1500000, 30, 'Active'),
('ReactJS Advanced', 1200000, 20, 'Inactive'),
('Graphic Design Basic', 800000, 15, 'Active'),
('MySQL Database Master', 500000, 10, 'Active');

INSERT INTO Enrollments (enrollment_id, student_id, course_id, enrollment_date, enrollment_status) VALUES
(1001, 1, 1, '2023-10-15', 'Active'),
(1002, 2, 4, '2023-11-20', 'Active'),
(1003, 1, 2, '2024-01-05', 'Pending'),
(1004, 3, 5, '2023-12-12', 'Cancelled'),
(1005, 4, 1, '2024-01-18', 'Active');

INSERT INTO Payments (payment_id, enrollment_id, amount, payment_date, payment_method) VALUES
(501, 1001, 2000000, '2023-10-15','Banking'),
(502, 1002, 800000, '2023-11-20','Credit Card'),
(503, 1005, 2000000, '2024-01-18','Wallet'),
(504, 1004, 500000, '2023-12-12','Banking'),
(505, 1001, 100000, '2023-10-16','Voucher');

-- UPDATE để giảm giá 10% cho tất cả các khóa học (Courses) đang có trạng thái là 'Inactive' 
UPDATE Courses
SET price = price * 0.9
WHERE courses_status = 'Inactive';

-- DELETE để xóa các bản ghi trong bảng Đăng ký (Enrollments) có trạng thái là 'Cancelled' và được tạo trước ngày 01/01/2024

-- PHẦN 2: TRUY VẤN CƠ BẢN

-- Câu 1 (5đ): Lấy danh sách các khóa học (course_name, price, duration) có giá lớn hơn 1.000.000 VNĐ và thời lượng trên 30 giờ
SELECT course_name, price, duration
FROM Courses
WHERE price > 1000000 AND duration > 30;

-- Câu 2 (5đ): Tìm thông tin học viên (full_name, email) có email thuộc tên miền '@gmail.com' và số dư tài khoản (balance) lớn hơn 500.000 VNĐ
SELECT full_name, email
FROM Students
WHERE email LIKE '%@gmail.com' AND balance > 500000;

-- Câu 3 (5đ): Hiển thị Top 3 khóa học có giá cao nhất, sắp xếp giảm dần. Sử dụng LIMIT và OFFSET để bỏ qua khóa học đắt nhất (lấy từ khóa thứ 2 đến thứ 4)
SELECT course_name, price
FROM Courses
ORDER BY price DESC
LIMIT 3 OFFSET 1;

-- PHẦN 3: TRUY VẤN NÂNG CAO

-- Câu 1 (6đ): Viết câu lệnh truy vấn để hiển thị các thông tin gồm: Tên học viên, Tên khóa học, Ngày đăng ký và Trạng thái đăng ký. Chỉ lấy các bản ghi có trạng thái là 'Active'
SELECT s.full_name, c.course_name, e.enrollment_date, e.enrollment_status
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.enrollment_status = 'Active';

-- Câu 2 (7đ): Tính tổng doanh thu (amount) của từng phương thức thanh toán (payment_method). Chỉ hiển thị phương thức nào có tổng doanh thu trên 2.000.000 VNĐ
SELECT payment_method, SUM(amount) AS total_revenue
FROM Payments
GROUP BY payment_method
HAVING SUM(amount) > 2000000;

-- Câu 3 (7đ): Tìm ra thông tin khóa học (course_name) chưa từng có học viên nào đăng ký (không tồn tại course_id trong bảng Enrollments)
SELECT c.course_name
FROM Courses c
WHERE c.course_id NOT IN (SELECT course_id FROM Enrollments);

-- PHẦN 4: INDEX & VIEW

-- Câu 1: Index
CREATE INDEX idx_student_email ON Students(email);

-- Câu 2: View
CREATE VIEW vw_student_enrollments AS
SELECT s.student_id, s.full_name,
       COUNT(e.course_id) AS total_active_courses,
       SUM(p.amount) AS total_payment
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id AND e.enrollment_status = 'Active'
LEFT JOIN Payments p ON e.enrollment_id = p.enrollment_id
GROUP BY s.student_id, s.full_name;

-- PHẦN 5: TRIGGER

-- Câu 1: 
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Enrollments
    SET enrollment_status = 'Active'
    WHERE enrollment_id = NEW.enrollment_id;
END;
//
DELIMITER ;

-- Câu 2: 
DELIMITER //
CREATE TRIGGER trg_prevent_duplicate_enrollment
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Enrollments
        WHERE student_id = NEW.student_id
          AND course_id = NEW.course_id
          AND enrollment_status IN ('Active','Pending')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Học viên đã đăng ký khóa học này rồi!';
    END IF;
END;
//
DELIMITER ;

-- PHẦN 6: STORED PROCEDURE

-- Câu 1: 
DELIMITER //
CREATE PROCEDURE sp_get_course_revenue (
    IN p_course_id INT,
    OUT p_total_revenue DECIMAL(15,2)
)
BEGIN
    SELECT IFNULL(SUM(p.amount),0) INTO p_total_revenue
    FROM Payments p
    JOIN Enrollments e ON p.enrollment_id = e.enrollment_id
    WHERE e.course_id = p_course_id;
END;
//
DELIMITER ;
-- Câu 2
