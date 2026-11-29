/* =============================================================================
   Hotel Booking Analytics — Snowflake
   Script : 02_silver_layer.sql
   Layer  : 🥈 SILVER (cleaned & conformed)
   Purpose: 1) Profile the Bronze data to find quality issues
            2) Create a strongly-typed Silver table
            3) Clean, standardise and filter the data into Silver
   ============================================================================= */

USE DATABASE HOTEL_DB;
USE SCHEMA PUBLIC;

/* -----------------------------------------------------------------------------
   PART 1 — DATA PROFILING (run these to see what needs fixing)
   ----------------------------------------------------------------------------- */

-- 1.1 Invalid or missing e-mail addresses
SELECT customer_email
FROM BRONZE_HOTEL_BOOKING
WHERE NOT (customer_email LIKE '%@%.%')
   OR customer_email IS NULL;

-- 1.2 Negative booking amounts
SELECT total_amount
FROM BRONZE_HOTEL_BOOKING
WHERE TRY_TO_NUMBER(total_amount, 10, 2) < 0;

-- 1.3 Check-out before check-in
SELECT check_in_date, check_out_date
FROM BRONZE_HOTEL_BOOKING
WHERE TRY_TO_DATE(check_out_date) < TRY_TO_DATE(check_in_date);

-- 1.4 Dates that cannot be parsed (e.g. '31-02-2024')
SELECT check_in_date, check_out_date
FROM BRONZE_HOTEL_BOOKING
WHERE TRY_TO_DATE(check_in_date)  IS NULL
   OR TRY_TO_DATE(check_out_date) IS NULL;

-- 1.5 Inconsistent booking status values (e.g. 'Confirmeeed')
SELECT booking_status, COUNT(*) AS cnt
FROM BRONZE_HOTEL_BOOKING
GROUP BY booking_status
ORDER BY cnt DESC;

/* -----------------------------------------------------------------------------
   PART 2 — SILVER TABLE (proper data types)
   ----------------------------------------------------------------------------- */
CREATE OR REPLACE TABLE SILVER_HOTEL_BOOKINGS (
    booking_id      VARCHAR,
    hotel_id        VARCHAR,
    hotel_city      VARCHAR,
    customer_id     VARCHAR,
    customer_name   VARCHAR,
    customer_email  VARCHAR,
    check_in_date   DATE,
    check_out_date  DATE,
    room_type       VARCHAR,
    num_guests      INTEGER,
    total_amount    FLOAT,
    currency        VARCHAR,
    booking_status  VARCHAR
);

/* -----------------------------------------------------------------------------
   PART 3 — CLEAN & LOAD
   Rules applied:
     • hotel_city / customer_name -> trimmed + Title Case
     • customer_email             -> lower-cased; invalid values set to NULL
     • check_in / check_out       -> cast to DATE; unparseable rows dropped
     • check_out < check_in       -> row dropped (logically impossible stay)
     • total_amount               -> cast to number; negatives made absolute
     • booking_status             -> typos ('Confirmeeed', 'Confirmd') fixed
   ----------------------------------------------------------------------------- */
INSERT INTO SILVER_HOTEL_BOOKINGS
SELECT
    booking_id,
    hotel_id,
    INITCAP(TRIM(hotel_city))                              AS hotel_city,
    customer_id,
    INITCAP(TRIM(customer_name))                           AS customer_name,
    CASE
        WHEN customer_email LIKE '%@%.%' THEN LOWER(TRIM(customer_email))
        ELSE NULL
    END                                                    AS customer_email,
    TRY_TO_DATE(NULLIF(check_in_date,  ''))                AS check_in_date,
    TRY_TO_DATE(NULLIF(check_out_date, ''))                AS check_out_date,
    room_type,
    TRY_TO_NUMBER(num_guests)                              AS num_guests,
    ABS(TRY_TO_NUMBER(total_amount, 10, 2))                AS total_amount,
    currency,
    CASE
        WHEN LOWER(booking_status) IN ('confirmeeed', 'confirmd') THEN 'Confirmed'
        ELSE booking_status
    END                                                    AS booking_status
FROM BRONZE_HOTEL_BOOKING
WHERE TRY_TO_DATE(check_in_date)  IS NOT NULL
  AND TRY_TO_DATE(check_out_date) IS NOT NULL
  AND TRY_TO_DATE(check_out_date) >= TRY_TO_DATE(check_in_date);

/* -----------------------------------------------------------------------------
   PART 4 — VALIDATE
   ----------------------------------------------------------------------------- */
SELECT COUNT(*) AS silver_row_count FROM SILVER_HOTEL_BOOKINGS;

SELECT booking_status, COUNT(*) AS cnt
FROM SILVER_HOTEL_BOOKINGS
GROUP BY booking_status;

SELECT * FROM SILVER_HOTEL_BOOKINGS LIMIT 30;
