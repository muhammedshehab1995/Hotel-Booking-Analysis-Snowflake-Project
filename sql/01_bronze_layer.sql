/* =============================================================================
   Hotel Booking Analytics — Snowflake
   Script : 01_bronze_layer.sql
   Layer  : 🥉 BRONZE (raw)
   Purpose: Land the raw CSV exactly as received. Every column is stored as
            STRING so that no row is rejected because of bad types — data
            quality is handled downstream in the Silver layer.
   ============================================================================= */

USE DATABASE HOTEL_DB;
USE SCHEMA PUBLIC;

-- -----------------------------------------------------------------------------
-- 1. Bronze table (schema-on-read: everything is a string)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE BRONZE_HOTEL_BOOKING (
    booking_id      STRING,
    hotel_id        STRING,
    hotel_city      STRING,
    customer_id     STRING,
    customer_name   STRING,
    customer_email  STRING,
    check_in_date   STRING,
    check_out_date  STRING,
    room_type       STRING,
    num_guests      STRING,
    total_amount    STRING,
    currency        STRING,
    booking_status  STRING
);

-- -----------------------------------------------------------------------------
-- 2. Load the staged file into Bronze
--    ON_ERROR = 'CONTINUE' skips malformed lines instead of failing the load
-- -----------------------------------------------------------------------------
COPY INTO BRONZE_HOTEL_BOOKING
FROM @STG_HOTEL_BOOKINGS
FILE_FORMAT = (FORMAT_NAME = FF_CSV)
ON_ERROR    = 'CONTINUE';

-- -----------------------------------------------------------------------------
-- 3. Validate the load
-- -----------------------------------------------------------------------------
SELECT COUNT(*) AS bronze_row_count FROM BRONZE_HOTEL_BOOKING;   -- expected: 2,000

SELECT * FROM BRONZE_HOTEL_BOOKING LIMIT 50;
