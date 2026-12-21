USE AirlineBookingDB;

-- ============================================================
-- TASK 1: Atomic Seat Booking (Single-Session Check)
-- ============================================================

-- [BEFORE booking -> Seat 3A on Flight 1 is 'Available']
SELECT seat_id, flight_id, seat_no, fare, status
FROM seats
WHERE flight_id = 1 AND seat_no = '3A';

-- Valid booking
CALL sp_book_seat(1, '3A', 'Meera Krishnan');

-- [Screenshot 2: AFTER booking -> Seat 3A is 'Booked' and booking row exists]
SELECT seat_id, flight_id, seat_no, fare, status
FROM seats
WHERE flight_id = 1 AND seat_no = '3A';

SELECT * FROM bookings WHERE flight_id = 1 ORDER BY booking_id;

-- Attempt duplicate booking (throws error: 'Seat is already booked.')
CALL sp_book_seat(1, '3A', 'Aditya Joshi');

-- ============================================================
-- TASK 2: Two-Session Concurrency Simulation
-- ============================================================
-- First reset Seat 3A on Flight 2 (2 -> '3A') so both sessions target an Available seat:
UPDATE seats SET status = 'Available' WHERE flight_id = 2 AND seat_no = '3A';
DELETE FROM bookings WHERE flight_id = 2 AND seat_id = (SELECT seat_id FROM seats WHERE flight_id = 2 AND seat_no = '3A');

-- Test A: READ COMMITTED (Open TWO query tabs/sessions in your SQL client)
-- --- Run in SESSION A ---
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT seat_id, status, fare FROM seats WHERE flight_id = 2 AND seat_no = '3A' FOR UPDATE;
-- (Leave Session A open and uncommitted, then switch to Session B)

-- --- Run in SESSION B (while Session A is still open) ---
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT seat_id, status, fare FROM seats WHERE flight_id = 2 AND seat_no = '3A' FOR UPDATE;
-- Session B BLOCKS waiting for Session A's row lock!

-- --- Back in SESSION A: update, insert, and COMMIT ---
UPDATE seats SET status = 'Booked' WHERE flight_id = 2 AND seat_no = '3A';
INSERT INTO bookings (flight_id, seat_id, passenger_name, fare_paid)
SELECT 2, seat_id, 'Session A User', fare FROM seats WHERE flight_id = 2 AND seat_no = '3A';
COMMIT;
-- Now Session B unblocks and sees status = 'Booked' (cannot double-book).
-- Run ROLLBACK in Session B.

-- Test B: SERIALIZABLE (Reset seat 2 / '3A' first, then run in two tabs)
-- --- Run in SESSION A ---
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT seat_id, status, fare FROM seats WHERE flight_id = 2 AND seat_no = '3A';

-- --- Run in SESSION B ---
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT seat_id, status, fare FROM seats WHERE flight_id = 2 AND seat_no = '3A';
UPDATE seats SET status = 'Booked' WHERE flight_id = 2 AND seat_no = '3A';
-- Session B BLOCKS immediately (even without FOR UPDATE) because SERIALIZABLE acquires shared/range locks.
-- Once Session A commits or rolls back, Session B either proceeds or hits a deadlock/serialization error.