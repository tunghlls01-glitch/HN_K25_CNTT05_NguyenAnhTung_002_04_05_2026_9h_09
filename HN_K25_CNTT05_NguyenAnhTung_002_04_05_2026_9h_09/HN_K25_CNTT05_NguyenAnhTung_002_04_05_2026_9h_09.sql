CREATE DATABASE khaosat02;
USE khaosat02;
-- phần 1: 
-- 1.1 tạo bảng phim 
CREATE TABLE Movies (
	movie_id VARCHAR(5) PRIMARY KEY,
    title VARCHAR(150) NOT NULL UNIQUE,
    genre VARCHAR(50) NOT NULL,
    duration INT NOT NULL CHECK(duration >= 0),
    ticket_price DECIMAL(10,2) NOT NULL CHECK(ticket_price > 0),
    status VARCHAR(20) CHECK((status IN ('Showing', 'Coming Soon', 'Ended')))
);
-- 1.2 bảng khách hàng 
CREATE TABLE Customers (
	customer_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    customer_type VARCHAR(50) CHECK((customer_type IN ('Standard', 'VIP', 'Student')))
);
-- 1.3 bảng đặt vé
CREATE TABLE Bookings (
	booking_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id VARCHAR(5),
    customer_id VARCHAR(5),
    booking_date DATE NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    UNIQUE(movie_id, customer_id),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);
-- 1.4 bảng thanh toán 
CREATE TABLE Payments (
	payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) CHECK((payment_method IN ('Thẻ', 'Ví điện tử', 'tiền mặt'))),
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);
-- Yêu cầu bổ sung 
-- 1. Thêm ràng buộc cho cột duration: thời lượng phải lớn hơn 0.
-- 2. Thiết lập giá trị mặc định cho cột status là 'Coming Soon'.
ALTER TABLE Movies
MODIFY status VARCHAR(20) CHECK((status IN ('Showing', 'Coming Soon', 'Ended'))) DEFAULT 'Coming Soon';
-- 3.Thêm cột release_year (INT) vào bảng Movies.
ALTER TABLE Movies
ADD release_year INT NOT NULL;
-- Phần 2: thêm dữ liệu
-- 2.1 Bảng Movies :
INSERT INTO Movies 
VALUES 
('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);
-- 2.2 Bảng Customers:
INSERT INTO Customers 
VALUES 
('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');
-- 2.3  Bảng Bookings:
INSERT INTO Bookings 
VALUES 
(1, 'V01', 'C01', '2025-11-10', 'A12'),
(2, 'V03', 'C03', '2025-11-12', 'B05'),
(3, 'V05', 'C05', '2025-11-15', 'F01'),
(4, 'V01', 'C02', '2025-12-01', 'A13'),
(5, 'V03', 'C01', '2025-12-05', 'C10'),
(6, 'V05', 'C04', '2025-12-10', 'G08'); 
-- 2.4 bảng Payments 
INSERT INTO Payments 
VALUES 
(1, 1, 100000.00, 'Ví điện tử'),
(2, 2, 90000.00, 'Tiền mặt'),
(3, 3, 150000.00, 'Thẻ'); 
-- Yêu cầu cập nhật xóa
-- 1. Cập nhật customer_type của khách hàng 'C02' thành 'VIP'.
UPDATE Customers
SET customer_type =  'VIP'
WHERE customer_id = 'C02';
-- 2. Giảm giá vé (ticket_price) đi 5% cho các phim thuộc thể loại 'Tâm lý'.
SET SQL_SAFE_UPDATES = 0;
UPDATE Movies
SET ticket_price = ticket_price - ticket_price * 0.05
WHERE genre = 'Tâm lý';
-- 3. Xóa các thanh toán (Payments) có số tiền nhỏ hơn 100,000.
DELETE
FROM Payments
WHERE amount < 100000;
-- 4.Cập nhật status của các phim sản xuất trước năm 2024 thành 'Ended'.
UPDATE Movies
SET status = 'Ended'
WHERE release_year < 2024;
-- 5.Cập nhật seat_number thành 'S00' cho khách 'C01' mượn trong tháng 11/2025 mà chưa có số ghế. 
UPDATE Bookings
SET seat_number = 'S00' 
WHERE customer_id = 'C01' AND (booking_date >= '2025-11-01' AND booking_date <= '2025-11-30') AND seat_number = NULL;
-- Phần 3: Truy vấn dữ liệu
-- 3.1 Liệt kê phim có giá vé từ 80,000 đến 120,000.
SELECT *
FROM Movies
WHERE ticket_price >= 80000 AND ticket_price <= 120000;
-- 3.2 Lấy full_name, email của khách hàng họ 'Nguyễn'.
SELECT full_name, email
FROM Customers 
WHERE full_name LIKE ('Nguyễn%');
-- 3.3 Hiển thị title, genre, sắp xếp theo duration giảm dần.
SELECT title, genre
FROM Movies
ORDER BY duration DESC;
-- 3.4 Lấy ra 3 bộ phim mới nhất (theo release_year).
SELECT *
FROM Movies 
ORDER BY release_year DESC
LIMIT 3;
-- 3.5 Hiển thị đơn đặt vé diễn ra trong tháng 11/2025.
SELECT *
FROM Bookings
WHERE booking_date >= '2025-11-01' AND booking_date <= '2025-11-30';
-- 3.6 Tìm phim có tên bắt đầu bằng 'L' hoặc kết thúc bằng 'i'.
SELECT *
FROM Movies
WHERE title LIKE 'L%' AND title LIKE '%i';
-- 3.7 Lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15'.
SELECT *
FROM Bookings
WHERE booking_date >= '2025-11-01' AND booking_date <= '2025-12-15';
-- 3.8 Sắp xếp danh sách khách hàng theo tên (A-Z). 
SELECT *
FROM Customers
ORDER BY full_name ASC;
-- Nâng cao 
-- 3.9 Hiển thị thông tin đặt vé của khách hàng loại 'VIP'.
SELECT b.booking_id, b.movie_id, b.customer_id, b.booking_date, b.seat_number,  c.customer_type
FROM Bookings b
JOIN Customers c
ON b.customer_id = c.customer_id
WHERE c.customer_type = 'VIP';
-- 3.10 Thống kê mỗi thể loại có bao nhiêu bộ phim.
SELECT m.genre, COUNT(m.title) AS 'Bộ phim'
FROM Movies m
GROUP BY m.genre;
-- 3.11 Liệt kê khách hàng và tổng số lần đặt vé (hiển thị cả người chưa đặt).
SELECT c.customer_id, c.full_name,c.email, COUNT(b.booking_id) AS 'Số lần đặt vé'
FROM Customers c
JOIN Bookings b
ON b.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.email;
-- 3.12 Tìm các bộ phim chưa từng được đặt vé.
SELECT *
FROM Movies
WHERE movie_id NOT IN (SELECT movie_id FROM Bookings);
-- 3.13 Tính tổng số tiền mỗi khách đã thanh toán.
SELECT c.full_name, SUM(m.ticket_price) AS 'Số tiền'
FROM Customers c
JOIN Bookings b
ON c.customer_id = b.customer_id
JOIN Movies m
ON m.movie_id = b.movie_id
GROUP BY c.customer_id, c.full_name, c.email;
-- 3.14 Hiển thị tên khách đã đặt trên 2 bộ phim khác nhau.
SELECT c.customer_id, c.full_name, c.email, COUNT(b.booking_id) AS total_booking
FROM Customers c
JOIN Bookings b
ON c.customer_id = b.customer_id
JOIN Movies m
ON m.movie_id = b.movie_id
GROUP BY c.customer_id, c.full_name, c.email
HAVING total_booking > 2;
-- 3.15 Tìm khách đã đặt phim có giá vé cao nhất.
SELECT c.customer_id, c.full_name, c.email
FROM Customers c
JOIN Bookings b
ON c.customer_id = b.customer_id
WHERE b.movie_id = (SELECT m.movie_id
FROM Movies m
ORDER BY m.ticket_price ASC
LIMIT 1);
-- 3.16 Liệt kê phim 'Hành động' đã được đặt vé ít nhất 1 lần.  
SELECT movie_id, title, genre
FROM Movies
WHERE genre = 'Hành động' AND movie_id IN (SELECT movie_id FROM Bookings);



