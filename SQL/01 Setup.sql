/* =============================================================================
   Hotel Booking Analytics — Snowflake
   Script : 01 Setup.sql
   Purpose: Create the database, CSV file format and internal stage used to
            ingest the raw hotel booking file.
   Run as : A role with CREATE DATABASE privileges (e.g. SYSADMIN)
   ============================================================================= */

-- -----------------------------------------------------------------------------
-- 1. Database
-- -----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS HOTEL_DB;
USE DATABASE HOTEL_DB;
USE SCHEMA PUBLIC;

-- -----------------------------------------------------------------------------
-- 2. File format — describes how Snowflake should parse the CSV
--    * Values may be wrapped in double quotes
--    * First line is a header row
--    * Empty strings and the literal 'NULL' are loaded as SQL NULL
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FILE FORMAT FF_CSV
    TYPE                         = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER                  = 1
    NULL_IF                      = ('NULL', 'null', '');

-- -----------------------------------------------------------------------------
-- 3. Internal stage — landing zone for the raw file
-- -----------------------------------------------------------------------------
CREATE OR REPLACE STAGE STG_HOTEL_BOOKINGS
    FILE_FORMAT = (FORMAT_NAME = FF_CSV);

-- -----------------------------------------------------------------------------
-- 4. Upload the source file to the stage
--    Option A (Snowsight UI): Data » Databases » HOTEL_DB » PUBLIC » Stages »
--                             STG_HOTEL_BOOKINGS » + Files » Data/Hotel Bookings Raw.csv
--    Option B (SnowSQL CLI) : run the PUT command below from your machine
-- -----------------------------------------------------------------------------
-- PUT 'file://Data/Hotel Bookings Raw.csv' @STG_HOTEL_BOOKINGS AUTO_COMPRESS = TRUE;

-- Verify the file landed in the stage
LIST @STG_HOTEL_BOOKINGS;
