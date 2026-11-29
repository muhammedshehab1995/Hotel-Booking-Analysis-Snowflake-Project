/* =============================================================================
   Hotel Booking Analytics — Snowflake
   Script : Dashboard/Dashboard Queries.sql
   Purpose: One query per tile of the Snowsight dashboard.
            In Snowsight: Projects » Dashboards » + Dashboard » New Tile »
            From SQL Worksheet » paste the query » pick the chart type below.
   Source : Gold layer tables only
   ============================================================================= */

USE DATABASE HOTEL_DB;
USE SCHEMA PUBLIC;

/* =========================  KPI SCORECARDS  ================================= */

-- KPI 1 · Total Bookings                         (Chart type: Scorecard)
SELECT COUNT(*) AS total_bookings
FROM GOLD_BOOKING_CLEAN;

-- KPI 2 · Total Revenue                          (Chart type: Scorecard)
SELECT SUM(total_amount) AS total_revenue
FROM GOLD_BOOKING_CLEAN;

-- KPI 3 · Average Booking Value                  (Chart type: Scorecard)
SELECT AVG(total_amount) AS avg_booking_value
FROM GOLD_BOOKING_CLEAN;

-- KPI 4 · Total Guests                           (Chart type: Scorecard)
SELECT SUM(num_guests) AS total_guests
FROM GOLD_BOOKING_CLEAN;

/* =========================  TREND CHARTS  =================================== */

-- Chart 1 · Revenue over time                    (Chart type: Line)
--           Tip: set the X-axis bucketing to "Month" in Snowsight
SELECT date, total_revenue
FROM GOLD_AGG_DAILY_BOOKING
ORDER BY date;

-- Chart 2 · Bookings over time                   (Chart type: Line)
SELECT date, total_booking
FROM GOLD_AGG_DAILY_BOOKING
ORDER BY date;

/* =========================  BREAKDOWN CHARTS  =============================== */

-- Chart 3 · Top 5 Cities by Revenue              (Chart type: Bar)
SELECT hotel_city, total_revenue
FROM GOLD_AGG_HOTEL_CITY_SALES
WHERE total_revenue IS NOT NULL
ORDER BY total_revenue DESC
LIMIT 5;

-- Chart 4 · Bookings by Status                   (Chart type: Bar)
SELECT booking_status, COUNT(*) AS total
FROM GOLD_BOOKING_CLEAN
GROUP BY booking_status
ORDER BY total DESC;

-- Chart 5 · Bookings by Room Type                (Chart type: Bar)
SELECT room_type, COUNT(*) AS total_bookings
FROM GOLD_BOOKING_CLEAN
GROUP BY room_type
ORDER BY total_bookings DESC;
