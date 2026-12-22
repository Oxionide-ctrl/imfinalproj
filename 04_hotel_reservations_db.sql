-- Ready-to-import MySQL 8.0 database script
-- Laboratory system: Hotel Reservation and Front Desk
-- Import using MySQL Workbench or: mysql -u root -p < filename.sql
SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS `Hotel Reservation and Front Desk`;
CREATE DATABASE `Hotel Reservation and Front Desk` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `Hotel Reservation and Front Desk`;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE room_types (type_id INT AUTO_INCREMENT PRIMARY KEY, type_name VARCHAR(60) NOT NULL, base_rate DECIMAL(10,2) NOT NULL, capacity INT NOT NULL) ENGINE=InnoDB;
CREATE TABLE rooms (room_id INT AUTO_INCREMENT PRIMARY KEY, room_no VARCHAR(10) UNIQUE NOT NULL, type_id INT NOT NULL, floor_no INT NOT NULL, room_status ENUM('Available','Maintenance','Inactive') DEFAULT 'Available', FOREIGN KEY(type_id) REFERENCES room_types(type_id)) ENGINE=InnoDB;
CREATE TABLE guests (guest_id INT AUTO_INCREMENT PRIMARY KEY, guest_name VARCHAR(120) NOT NULL, email VARCHAR(120), phone VARCHAR(30)) ENGINE=InnoDB;
CREATE TABLE reservations (reservation_id INT AUTO_INCREMENT PRIMARY KEY, guest_id INT NOT NULL, room_id INT NOT NULL, check_in DATE NOT NULL, check_out DATE NOT NULL, guests_count INT NOT NULL, booking_status ENUM('Reserved','Checked-in','Checked-out','Cancelled') NOT NULL, FOREIGN KEY(guest_id) REFERENCES guests(guest_id), FOREIGN KEY(room_id) REFERENCES rooms(room_id)) ENGINE=InnoDB;
CREATE TABLE payments (payment_id INT AUTO_INCREMENT PRIMARY KEY, reservation_id INT NOT NULL, payment_date DATE NOT NULL, amount DECIMAL(10,2) NOT NULL, payment_method ENUM('Cash','Card','E-wallet') NOT NULL, payment_status ENUM('Paid','Partial','Unpaid') NOT NULL, FOREIGN KEY(reservation_id) REFERENCES reservations(reservation_id)) ENGINE=InnoDB;

-- Demo account. Username: admin | Password: admin123
-- The password is stored as a Werkzeug password hash; verify with check_password_hash().
CREATE TABLE users (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(50) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL, full_name VARCHAR(120) NOT NULL, role ENUM('admin','staff') NOT NULL DEFAULT 'staff', is_active TINYINT(1) NOT NULL DEFAULT 1, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB;
INSERT INTO users (username, password_hash, full_name, role, is_active) VALUES
  ('admin', 'scrypt:32768:8:1$hsj_XSFlA3j6vHZX5ZggsA$wYsG6iQztk0iTux3LMkPc3LlTIfIV1qQlwq4dDRUyoGV5RpBXNBSNNxCJBgtj6mUQvYjNn0fzSoxZRrf1OGvxg', 'System Administrator', 'admin', 1),
  ('staff', 'scrypt:32768:8:1$hsj_XSFlA3j6vHZX5ZggsA$wYsG6iQztk0iTux3LMkPc3LlTIfIV1qQlwq4dDRUyoGV5RpBXNBSNNxCJBgtj6mUQvYjNn0fzSoxZRrf1OGvxg', 'Demo Staff', 'staff', 1);

-- Add the application-specific sample records below.
INSERT INTO room_types (type_name, base_rate, capacity) VALUES
  ('Standard', 1800, 2),
  ('Deluxe', 2800, 3),
  ('Family', 4200, 5),
  ('Suite', 5500, 4);

INSERT INTO rooms (room_no, type_id, floor_no, room_status) VALUES
  ('101', 2, 1, 'Available'),
  ('102', 3, 1, 'Available'),
  ('103', 4, 1, 'Available'),
  ('104', 1, 2, 'Available'),
  ('105', 2, 2, 'Available'),
  ('106', 3, 2, 'Available'),
  ('107', 4, 2, 'Available'),
  ('108', 1, 3, 'Available'),
  ('109', 2, 3, 'Maintenance'),
  ('110', 3, 3, 'Available'),
  ('111', 4, 3, 'Available'),
  ('112', 1, 4, 'Available'),
  ('113', 2, 4, 'Available'),
  ('114', 3, 4, 'Available'),
  ('115', 4, 4, 'Available'),
  ('116', 1, 5, 'Available'),
  ('117', 2, 5, 'Available'),
  ('118', 3, 5, 'Maintenance'),
  ('119', 4, 5, 'Available'),
  ('120', 1, 6, 'Available');

INSERT INTO guests (guest_name, email, phone) VALUES
  ('Guest 1', 'guest1@example.com', '09200000001'),
  ('Guest 2', 'guest2@example.com', '09200000002'),
  ('Guest 3', 'guest3@example.com', '09200000003'),
  ('Guest 4', 'guest4@example.com', '09200000004'),
  ('Guest 5', 'guest5@example.com', '09200000005'),
  ('Guest 6', 'guest6@example.com', '09200000006'),
  ('Guest 7', 'guest7@example.com', '09200000007'),
  ('Guest 8', 'guest8@example.com', '09200000008'),
  ('Guest 9', 'guest9@example.com', '09200000009'),
  ('Guest 10', 'guest10@example.com', '09200000010'),
  ('Guest 11', 'guest11@example.com', '09200000011'),
  ('Guest 12', 'guest12@example.com', '09200000012'),
  ('Guest 13', 'guest13@example.com', '09200000013'),
  ('Guest 14', 'guest14@example.com', '09200000014'),
  ('Guest 15', 'guest15@example.com', '09200000015'),
  ('Guest 16', 'guest16@example.com', '09200000016'),
  ('Guest 17', 'guest17@example.com', '09200000017'),
  ('Guest 18', 'guest18@example.com', '09200000018'),
  ('Guest 19', 'guest19@example.com', '09200000019'),
  ('Guest 20', 'guest20@example.com', '09200000020'),
  ('Guest 21', 'guest21@example.com', '09200000021'),
  ('Guest 22', 'guest22@example.com', '09200000022'),
  ('Guest 23', 'guest23@example.com', '09200000023'),
  ('Guest 24', 'guest24@example.com', '09200000024'),
  ('Guest 25', 'guest25@example.com', '09200000025');

INSERT INTO reservations (guest_id, room_id, check_in, check_out, guests_count, booking_status) VALUES
  (2, 2, '2026-12-02', '2026-12-04', 2, 'Checked-in'),
  (3, 3, '2026-12-03', '2026-12-05', 3, 'Checked-out'),
  (4, 4, '2026-12-04', '2026-12-06', 4, 'Cancelled'),
  (5, 5, '2026-12-05', '2026-12-07', 1, 'Reserved'),
  (6, 6, '2026-12-06', '2026-12-08', 2, 'Checked-in'),
  (7, 7, '2026-12-07', '2026-12-09', 3, 'Checked-out'),
  (8, 8, '2026-12-08', '2026-12-10', 4, 'Cancelled'),
  (9, 9, '2026-12-09', '2026-12-11', 1, 'Reserved'),
  (10, 10, '2026-12-10', '2026-12-12', 2, 'Checked-in'),
  (11, 11, '2026-12-11', '2026-12-13', 3, 'Checked-out'),
  (12, 12, '2026-12-12', '2026-12-14', 4, 'Cancelled'),
  (13, 13, '2026-12-13', '2026-12-15', 1, 'Reserved'),
  (14, 14, '2026-12-14', '2026-12-16', 2, 'Checked-in'),
  (15, 15, '2026-12-15', '2026-12-17', 3, 'Checked-out'),
  (16, 16, '2026-12-16', '2026-12-18', 4, 'Cancelled'),
  (17, 17, '2026-12-17', '2026-12-19', 1, 'Reserved'),
  (18, 18, '2026-12-18', '2026-12-20', 2, 'Checked-in'),
  (19, 19, '2026-12-19', '2026-12-21', 3, 'Checked-out'),
  (20, 20, '2026-12-20', '2026-12-22', 4, 'Cancelled'),
  (21, 1, '2026-12-21', '2026-12-23', 1, 'Reserved'),
  (22, 2, '2026-12-22', '2026-12-24', 2, 'Checked-in'),
  (23, 3, '2026-12-23', '2026-12-25', 3, 'Checked-out'),
  (24, 4, '2026-12-24', '2026-12-26', 4, 'Cancelled'),
  (25, 5, '2026-12-25', '2026-12-27', 1, 'Reserved'),
  (1, 6, '2026-12-01', '2026-12-03', 2, 'Checked-in'),
  (2, 7, '2026-12-02', '2026-12-04', 3, 'Checked-out'),
  (3, 8, '2026-12-03', '2026-12-05', 4, 'Cancelled'),
  (4, 9, '2026-12-04', '2026-12-06', 1, 'Reserved'),
  (5, 10, '2026-12-05', '2026-12-07', 2, 'Checked-in'),
  (6, 11, '2026-12-06', '2026-12-08', 3, 'Checked-out');

INSERT INTO payments (reservation_id, payment_date, amount, payment_method, payment_status) VALUES
  (1, '2026-12-02', 1600, 'Card', 'Partial'),
  (2, '2026-12-03', 1700, 'E-wallet', 'Unpaid'),
  (3, '2026-12-04', 1800, 'Cash', 'Paid'),
  (4, '2026-12-05', 1900, 'Card', 'Partial'),
  (5, '2026-12-06', 2000, 'E-wallet', 'Unpaid'),
  (6, '2026-12-07', 2100, 'Cash', 'Paid'),
  (7, '2026-12-08', 2200, 'Card', 'Partial'),
  (8, '2026-12-09', 2300, 'E-wallet', 'Unpaid'),
  (9, '2026-12-10', 2400, 'Cash', 'Paid'),
  (10, '2026-12-11', 2500, 'Card', 'Partial'),
  (11, '2026-12-12', 2600, 'E-wallet', 'Unpaid'),
  (12, '2026-12-13', 2700, 'Cash', 'Paid'),
  (13, '2026-12-14', 2800, 'Card', 'Partial'),
  (14, '2026-12-15', 2900, 'E-wallet', 'Unpaid'),
  (15, '2026-12-16', 3000, 'Cash', 'Paid'),
  (16, '2026-12-17', 3100, 'Card', 'Partial'),
  (17, '2026-12-18', 3200, 'E-wallet', 'Unpaid'),
  (18, '2026-12-19', 3300, 'Cash', 'Paid'),
  (19, '2026-12-20', 3400, 'Card', 'Partial'),
  (20, '2026-12-21', 3500, 'E-wallet', 'Unpaid'),
  (21, '2026-12-22', 3600, 'Cash', 'Paid'),
  (22, '2026-12-23', 3700, 'Card', 'Partial'),
  (23, '2026-12-24', 3800, 'E-wallet', 'Unpaid'),
  (24, '2026-12-25', 3900, 'Cash', 'Paid'),
  (25, '2026-12-01', 4000, 'Card', 'Partial'),
  (26, '2026-12-02', 4100, 'E-wallet', 'Unpaid'),
  (27, '2026-12-03', 4200, 'Cash', 'Paid'),
  (28, '2026-12-04', 4300, 'Card', 'Partial'),
  (29, '2026-12-05', 4400, 'E-wallet', 'Unpaid'),
  (30, '2026-12-06', 4500, 'Cash', 'Paid');

-- Optional SQL views for reporting
CREATE VIEW v_reservation_revenue AS
SELECT r.reservation_id,g.guest_name,rm.room_no,rt.type_name,r.check_in,r.check_out,
DATEDIFF(r.check_out,r.check_in) AS nights,COALESCE(SUM(p.amount),0) AS amount_paid
FROM reservations r JOIN guests g ON r.guest_id=g.guest_id
JOIN rooms rm ON r.room_id=rm.room_id JOIN room_types rt ON rm.type_id=rt.type_id
LEFT JOIN payments p ON r.reservation_id=p.reservation_id GROUP BY r.reservation_id;
-- End of script