-- Run AFTER importing the database. Sets admin and staff password to admin123.
USE `Hotel Reservation and Front Desk`;
UPDATE users SET password_hash = 'scrypt:32768:8:1$vAKrV6N4UlbwKvh7$cd344205e1d4d86927c48f11823ac98585a218c7c91468a28c2271edd2b1092e2a0af4af50f3a0487e9e09237aeed2db8b37e56108db266f5d3eb4b577286a0f' WHERE username IN ('admin','staff');
