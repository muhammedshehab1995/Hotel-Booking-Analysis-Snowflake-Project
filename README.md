<div align="center">

# 🏨 End-to-End Hotel Booking Data Engineering Project in Snowflake

**Raw CSV ➜ Bronze ➜ Silver ➜ Gold ➜ Snowsight Dashboard**

![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=for-the-badge&logo=snowflake&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)
![Medallion](https://img.shields.io/badge/Architecture-Medallion-CD7F32?style=for-the-badge)
![Snowsight](https://img.shields.io/badge/BI-Snowsight-7B61FF?style=for-the-badge)

</div>

---

## 📌 Project Overview

This project builds a complete **data engineering pipeline in Snowflake** for a hotel booking business.
A messy raw booking file is ingested, cleaned and modelled using the **Medallion Architecture**
(Bronze → Silver → Gold), and the curated Gold tables feed an interactive **Snowsight dashboard**
that tracks revenue, bookings, guests and city performance.

The goal is to show the full lifecycle a data engineer owns in a real project:

- **Ingestion** — file formats, internal stages and `COPY INTO`
- **Data quality** — profiling, cleansing rules and validation checks
- **Modelling** — layered tables with clear responsibilities
- **Serving** — business-ready aggregates and a KPI dashboard

---

## 🏗️ Architecture

<p align="center">
  <img src="Assets/Architecture%20Diagram.png" alt="Hotel Analytics Architecture" width="850"/>
</p>

| Layer | Table(s) | Responsibility |
|---|---|---|
| 🥉 **Bronze** — Raw | `BRONZE_HOTEL_BOOKING` | Land the CSV as-is; every column is `STRING` so no record is lost at load time |
| 🥈 **Silver** — Cleaned | `SILVER_HOTEL_BOOKINGS` | Typed columns, standardised text, invalid values nulled, impossible records removed |
| 🥇 **Gold** — Business Ready | `GOLD_AGG_DAILY_BOOKING`, `GOLD_AGG_HOTEL_CITY_SALES`, `GOLD_BOOKING_CLEAN` | Aggregated, analytics-ready tables that power the dashboard |
| 📊 **Dashboard** | Snowsight | KPI scorecards, trend lines and breakdown charts |

---

## 🗂️ Repository Structure

```
Hotel-Booking-Analysis-Snowflake-Project/
├── Assets/
│   └── Architecture Diagram.png    # Architecture diagram
├── Data/
│   └── Hotel Bookings Raw.csv      # Raw source data (2,000 bookings)
├── SQL/
│   ├── 01 Setup.sql                # Database, file format, stage
│   ├── 02 Bronze Layer.sql         # 🥉 Raw ingestion with COPY INTO
│   ├── 03 Silver Layer.sql         # 🥈 Profiling + cleaning + typed table
│   └── 04 Gold Layer.sql           # 🥇 Business aggregates
├── Dashboard/
│   └── Dashboard Queries.sql       # One query per Snowsight tile
├── LICENSE                         # MIT
└── README.md
```

---

## 📄 Dataset

`Data/Hotel Bookings Raw.csv` — **2,000 hotel bookings** with check-in dates from Nov 2024 to May 2026.

| Column | Description |
|---|---|
| `booking_id` | Unique booking identifier (UUID) |
| `hotel_id` / `hotel_city` | Hotel and its city |
| `customer_id` / `customer_name` / `customer_email` | Guest details |
| `check_in_date` / `check_out_date` | Stay dates |
| `room_type` | Standard, Deluxe, Suite |
| `num_guests` | Number of guests (1–5) |
| `total_amount` / `currency` | Booking value in USD, EUR or INR |
| `booking_status` | Confirmed, Cancelled, No-Show |

The file was **intentionally dirty** to simulate real-world source data.

---

## 🧹 Data Quality Issues & How They Were Fixed (Silver Layer)

| Issue found in Bronze | Rows affected | Fix applied in Silver |
|---|---|---|
| Invalid e-mail addresses (e.g. `invalid-email`) | ~400 | Set to `NULL`; valid e-mails lower-cased and trimmed |
| Negative `total_amount` | 176 | Converted to absolute value with `ABS()` |
| Impossible dates (e.g. `31-02-2024`) | 200 | Parsed with `TRY_TO_DATE`; unparseable rows dropped |
| Check-out date before check-in date | 71 | Row dropped — not a valid stay |
| Typo in status (`Confirmeeed`) | 227 | Standardised to `Confirmed` |
| Untidy text in names / cities | — | `INITCAP(TRIM())` for consistent Title Case |
| Everything stored as text | all | Cast to `DATE`, `INTEGER`, `FLOAT` |

➡️ **Result:** 2,000 raw rows → **~1,729 clean, trustworthy rows** in Silver/Gold.

---

## 🥇 Gold Layer — Business Tables

| Table | Grain | Used for |
|---|---|---|
| `GOLD_AGG_DAILY_BOOKING` | One row per check-in date | Revenue & booking trends |
| `GOLD_AGG_HOTEL_CITY_SALES` | One row per city | Top-city revenue ranking |
| `GOLD_BOOKING_CLEAN` | One row per booking | KPIs, status and room-type breakdowns |

---

## 📊 Dashboard (Snowsight)

Built in **Snowsight** directly on the Gold tables. All tile queries are in [`Dashboard/Dashboard Queries.sql`](Dashboard/Dashboard%20Queries.sql).

| Tile | Type | Question it answers |
|---|---|---|
| Total Bookings | Scorecard | How many valid bookings do we have? |
| Total Revenue | Scorecard | How much did we earn? |
| Average Booking Value | Scorecard | What is a typical booking worth? |
| Total Guests | Scorecard | How many guests did we host? |
| Revenue over Time | Line | How is revenue trending? |
| Bookings over Time | Line | Is demand growing or seasonal? |
| Top 5 Cities by Revenue | Bar | Which locations perform best? |
| Bookings by Status | Bar | What share is cancelled or no-show? |
| Bookings by Room Type | Bar | Which room types are most popular? |

---

## 🚀 How to Run It

1. **Get a Snowflake account** — a [free trial](https://signup.snowflake.com/) is enough.
2. **Run `SQL/01 Setup.sql`** — creates `HOTEL_DB`, the `FF_CSV` file format and the `STG_HOTEL_BOOKINGS` stage.
3. **Upload the data** — in Snowsight open the stage and upload `Data/Hotel Bookings Raw.csv`
   (or use `PUT` from SnowSQL — the command is in the setup script).
4. **Run the layers in order:**
   ```
   SQL/02 Bronze Layer.sql   →   SQL/03 Silver Layer.sql   →   SQL/04 Gold Layer.sql
   ```
5. **Build the dashboard** — in Snowsight go to *Projects → Dashboards → + Dashboard*,
   add a tile per query from `Dashboard/Dashboard Queries.sql` and choose the chart type noted in the comments.

---

## 🧠 Skills Demonstrated

- **Snowflake**: databases, file formats, internal stages, `COPY INTO`, `ON_ERROR` handling, CTAS
- **Data Engineering**: Medallion (Bronze/Silver/Gold) architecture, layered ELT design
- **Data Quality**: profiling queries, defensive casting with `TRY_TO_DATE` / `TRY_TO_NUMBER`, business-rule validation
- **SQL**: `CASE`, string functions (`INITCAP`, `TRIM`, `LOWER`), aggregations, filtering
- **Analytics & BI**: KPI design and dashboarding in Snowsight

---

## 🔮 Possible Next Steps

- Split layers into dedicated `BRONZE` / `SILVER` / `GOLD` schemas with role-based access
- Automate ingestion with **Snowpipe** and orchestration with **Streams & Tasks**
- Convert amounts to a single currency using an exchange-rate dimension
- Rebuild the transformations in **dbt** with tests and documentation

---

## 👤 Author

**Muhammed Shehab** — Data Engineer

[![GitHub](https://img.shields.io/badge/GitHub-muhammedshehab1995-181717?style=flat&logo=github)](https://github.com/muhammedshehab1995)

⭐ If you found this project useful, consider giving it a star!
