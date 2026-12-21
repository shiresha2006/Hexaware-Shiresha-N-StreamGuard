DROP DATABASE IF EXISTS AirlineBookingDB;
CREATE DATABASE AirlineBookingDB;
USE AirlineBookingDB;

CREATE TABLE flights (
    flight_id   INT PRIMARY KEY,
    flight_no   VARCHAR(10) NOT NULL UNIQUE,
    origin      VARCHAR(40) NOT NULL,
    destination VARCHAR(40) NOT NULL,
    flight_date DATE NOT NULL
);

CREATE TABLE seats (
    seat_id    INT AUTO_INCREMENT PRIMARY KEY,
    flight_id  INT NOT NULL,
    seat_no    VARCHAR(5) NOT NULL,
    seat_class VARCHAR(20) NOT NULL,
    fare       DECIMAL(10,2) NOT NULL CHECK (fare > 0),
    status     VARCHAR(20) NOT NULL DEFAULT 'Available', -- 'Available' or 'Booked'
    UNIQUE (flight_id, seat_no),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id) ON DELETE CASCADE
);

CREATE TABLE bookings (
    booking_id     INT AUTO_INCREMENT PRIMARY KEY,
    flight_id      INT NOT NULL,
    seat_id        INT NOT NULL,
    passenger_name VARCHAR(80) NOT NULL,
    fare_paid      DECIMAL(10,2) NOT NULL CHECK (fare_paid > 0),
    booked_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id) ON DELETE RESTRICT,
    FOREIGN KEY (seat_id)   REFERENCES seats(seat_id)     ON DELETE RESTRICT
);

INSERT INTO flights (flight_id, flight_no, origin, destination, flight_date) VALUES
(1, 'AI-101', 'Chennai',   'Delhi',  '2026-12-28'),
(2, '6E-204', 'Bengaluru', 'Mumbai', '2026-12-29');

INSERT INTO seats (flight_id, seat_no, seat_class, fare, status) VALUES
-- Flight 1: AI-101
(1, '1A', 'Business', 12000.00, 'Booked'),
(1, '1B', 'Business', 12000.00, 'Booked'), -- Tied fare with 1A
(1, '2A', 'Economy',   6500.00, 'Booked'),
(1, '2B', 'Economy',   6500.00, 'Booked'), -- Tied fare with 2A
(1, '3A', 'Economy',   5000.00, 'Available'), -- Target seat for booking & concurrency tests
-- Flight 2: 6E-204
(2, '1A', 'Business', 10000.00, 'Booked'),
(2, '2A', 'Economy',   4500.00, 'Booked'),
(2, '2B', 'Economy',   4500.00, 'Booked'), -- Tied fare with 2A
(2, '3A', 'Economy',   4000.00, 'Available');

INSERT INTO bookings (flight_id, seat_id, passenger_name, fare_paid, booked_at) VALUES
(1, 1, 'Arjun Rao',    12000.00, '2026-12-18 09:00:00'),
(1, 2, 'Priya Sharma', 12000.00, '2026-12-18 09:15:00'),
(1, 3, 'Vikram Menon',  6500.00, '2026-12-19 11:00:00'),
(1, 4, 'Divya Iyer',    6500.00, '2026-12-19 11:20:00'),
(2, 6, 'Karthik Nair', 10000.00, '2026-12-18 14:00:00'),
(2, 7, 'Sneha Reddy',   4500.00, '2026-12-19 16:00:00'),
(2, 8, 'Rohan Verma',   4500.00, '2026-12-19 16:30:00');

-- Stored procedure for atomic seat booking
DROP PROCEDURE IF EXISTS sp_book_seat;

DELIMITER //
CREATE PROCEDURE sp_book_seat(
    IN p_flight_id      INT,
    IN p_seat_no        VARCHAR(5),
    IN p_passenger_name VARCHAR(80)
)
BEGIN
    DECLARE v_seat_id INT;
    DECLARE v_status  VARCHAR(20);
    DECLARE v_fare    DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock the target seat row to prevent double-booking
    SELECT seat_id, status, fare
      INTO v_seat_id, v_status, v_fare
    FROM seats
    WHERE flight_id = p_flight_id AND seat_no = p_seat_no
    FOR UPDATE;

    IF v_seat_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking failed: Seat does not exist.';
    END IF;

    IF v_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking failed: Seat is already booked.';
    END IF;

    UPDATE seats
    SET status = 'Booked'
    WHERE seat_id = v_seat_id;

    INSERT INTO bookings (flight_id, seat_id, passenger_name, fare_paid)
    VALUES (p_flight_id, v_seat_id, p_passenger_name, v_fare);

    COMMIT;
END //
DELIMITER ;