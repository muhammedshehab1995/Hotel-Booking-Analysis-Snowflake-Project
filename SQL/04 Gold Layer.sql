/* =============================================================================
   Hotel Booking Analytics — Snowflake
   Script : 04 Gold Layer.sql
   Layer  : 🥇 GOLD (business-ready)
   Purpose: Publish aggregated, analytics-ready tables that power the
            Snowsight dashboard.
   ============================================================================= */

USE DATABASE HOTEL_DB;
USE SCHEMA PUBLIC;

-- -----------------------------------------------------------------------------
-- 1. Daily bookings & revenue  (trend charts)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE GOLD_AGG_DAILY_BOOKING AS
SELECT
    check_in_date      AS date,
    COUNT(*)           AS total_booking,
    SUM(total_amount)  AS total_revenue
FROM SILVER_HOTEL_BOOKINGS
GROUP BY check_in_date
ORDER BY date;

-- -----------------------------------------------------------------------------
-- 2. Revenue by hotel city  (top-city ranking)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE GOLD_AGG_HOTEL_CITY_SALES AS
SELECT
    hotel_city,
    SUM(total_amount)  AS total_revenue
FROM SILVER_HOTEL_BOOKINGS
GROUP BY hotel_city
ORDER BY total_revenue DESC;

-- -----------------------------------------------------------------------------
-- 3. Clean booking-level table  (KPIs and breakdowns)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TABLE GOLD_BOOKING_CLEAN AS
SELECT
    booking_id,
    hotel_id,
    hotel_city,
    customer_id,
    customer_name,
    customer_email,
    check_in_date,
    check_out_date,
    room_type,
    num_guests,
    total_amount,
    currency,
    booking_status
FROM SILVER_HOTEL_BOOKINGS;

-- -----------------------------------------------------------------------------
-- 4. Validate
-- -----------------------------------------------------------------------------
SELECT * FROM GOLD_AGG_DAILY_BOOKING    LIMIT 30;
SELECT * FROM GOLD_AGG_HOTEL_CITY_SALES LIMIT 30;
SELECT COUNT(*) AS gold_row_count FROM GOLD_BOOKING_CLEAN;
