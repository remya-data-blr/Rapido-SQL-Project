-- RAPIDO PROJECT 
-- ================

-- 1. Allow local file import
SET GLOBAL local_infile = 1;

-- 2. Create Database
DROP DATABASE IF EXISTS rapido;
CREATE DATABASE rapido;
USE rapido;

-- 3. Create Table 
CREATE TABLE rapido_rides (
    ride_id VARCHAR(20),
    ride_date VARCHAR(20),
    ride_hour INT,
    pickup_zone VARCHAR(50),
    drop_zone VARCHAR(50),
    distance_km DECIMAL(6,2),
    traffic_level VARCHAR(20),
    driver_availability_score DECIMAL(4,2),
    customer_cancelled INT,
    status VARCHAR(20),
    delivery_time_mins DECIMAL(6,2),
    fare_inr DECIMAL(8,2)
);

-- 4. Import CSV (100,000 rows)
LOAD DATA LOCAL INFILE 'C:/Users/HP/rapido_100k.csv'
INTO TABLE rapido.rapido_rides
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 5. Verify 
SELECT COUNT(*) AS total_rows FROM rapido.rapido_rides;
SELECT * FROM rapido.rapido_rides LIMIT 10;

-- ==========================================
-- RAPIDO - ADVANCED SQL ANALYSIS
-- Table: rapido.rapido_rides
-- ==========================================

-- Q1 - CTE + Cancellation Rate by Zone
WITH zone_stats AS (
  SELECT pickup_zone,
    COUNT(*) AS total_rides,
    SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) AS cancelled_rides
  FROM rapido.rapido_rides
  GROUP BY pickup_zone
)
SELECT pickup_zone, total_rides, cancelled_rides,
  ROUND(cancelled_rides * 100.0 / total_rides, 2) AS cancellation_pct
FROM zone_stats
ORDER BY cancellation_pct DESC;

-- Q2 - Window Function - RANK Zones by Revenue
SELECT pickup_zone,
  SUM(fare_inr) AS total_revenue,
  RANK() OVER (ORDER BY SUM(fare_inr) DESC) AS revenue_rank,
  DENSE_RANK() OVER (ORDER BY AVG(delivery_time_mins) DESC) AS slowest_rank
FROM rapido.rapido_rides
WHERE status='Completed'
GROUP BY pickup_zone;

-- Q3 - ROW_NUMBER - Top 3 Longest Rides Per Zone
WITH ranked AS (
  SELECT pickup_zone, ride_id, distance_km, delivery_time_mins, fare_inr,
    ROW_NUMBER() OVER (PARTITION BY pickup_zone ORDER BY delivery_time_mins DESC) AS rn
  FROM rapido.rapido_rides
  WHERE status='Completed'
)
SELECT * FROM ranked WHERE rn <= 3;

-- Q4 - CASE WHEN + HAVING - Problem Zones
SELECT pickup_zone,
  ROUND(AVG(delivery_time_mins),1) AS avg_delivery,
  CASE
    WHEN AVG(delivery_time_mins) > 50 THEN 'Critical - Need Drivers'
    WHEN AVG(delivery_time_mins) > 30 THEN 'Watch - Slow'
    ELSE 'Good'
  END AS zone_status
FROM rapido.rapido_rides
WHERE status='Completed'
GROUP BY pickup_zone
HAVING AVG(delivery_time_mins) > 30
ORDER BY avg_delivery DESC;

-- Q5 - Subquery - Zones Above Average Fare
SELECT pickup_zone, ROUND(AVG(fare_inr),2) AS avg_fare
FROM rapido.rapido_rides
WHERE status='Completed'
GROUP BY pickup_zone
HAVING AVG(fare_inr) > (SELECT AVG(fare_inr) FROM rapido.rapido_rides WHERE status='Completed')
ORDER BY avg_fare DESC;

-- Q6 - LAG - Hour vs Previous Hour Trend
WITH hourly AS (
  SELECT ride_hour, COUNT(*) AS rides
  FROM rapido.rapido_rides
  GROUP BY ride_hour
)
SELECT ride_hour, rides,
  LAG(rides) OVER (ORDER BY ride_hour) AS prev_hour_rides,
  rides - LAG(rides) OVER (ORDER BY ride_hour) AS change_vs_prev_hour
FROM hourly;