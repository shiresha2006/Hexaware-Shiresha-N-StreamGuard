USE AirlineBookingDB;

-- ============================================================
-- TASK 3: Passenger Fare Ranking per Flight (RANK vs DENSE_RANK)
-- ============================================================
SELECT f.flight_no,
       b.passenger_name,
       s.seat_no,
       b.fare_paid,
       RANK()       OVER (PARTITION BY f.flight_id ORDER BY b.fare_paid DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY f.flight_id ORDER BY b.fare_paid DESC) AS fare_dense_rank
FROM bookings b
INNER JOIN flights f ON b.flight_id = f.flight_id
INNER JOIN seats s   ON b.seat_id   = s.seat_id
ORDER BY f.flight_no, b.fare_paid DESC, b.booking_id;

-- ============================================================
-- TASK 4: CTE Rewrite + Running Total of Revenue per Flight
-- ============================================================
WITH FlightBookings AS (
    SELECT f.flight_id,
           f.flight_no,
           b.booking_id,
           b.passenger_name,
           s.seat_no,
           b.fare_paid
    FROM bookings b
    INNER JOIN flights f ON b.flight_id = f.flight_id
    INNER JOIN seats s   ON b.seat_id   = s.seat_id
)
SELECT flight_no,
       passenger_name,
       seat_no,
       fare_paid,
       RANK()       OVER (PARTITION BY flight_id ORDER BY fare_paid DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare_paid DESC) AS fare_dense_rank,
       SUM(fare_paid) OVER (
           PARTITION BY flight_id
           ORDER BY fare_paid DESC, booking_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_flight_revenue
FROM FlightBookings
ORDER BY flight_no, fare_paid DESC, booking_id;