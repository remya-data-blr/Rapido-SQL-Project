# 🚀 Rapido Rides - SQL + Python Data Analysis

Analyzed 100,000 Rapido rides in Bengaluru to find cancellation, revenue, traffic & zone problems using Python + Advanced SQL.

## 📁 Files
| File | What it does |
| Rapido Analysis.ipynb | Python - Generates 100k data + EDA |
| rapido_100k.csv | Dataset - 100k rows, 6 zones |
| RAPIDO.Analysis.sql | Advanced SQL - 6 Queries (CTE, Window, RANK, LAG) |

## 🛢️ Database Setup
```sql
CREATE DATABASE rapido;
CREATE TABLE rapido_rides (
  ride_id VARCHAR(20), ride_date VARCHAR(20), ride_hour INT,
  pickup_zone VARCHAR(50), drop_zone VARCHAR(50),
  distance_km DECIMAL(6,2), traffic_level VARCHAR(20),
  driver_availability_score DECIMAL(4,2),
  customer_cancelled INT, status VARCHAR(20),
  delivery_time_mins DECIMAL(6,2), fare_inr DECIMAL(8,2)
);
```

## 📊 Key Findings

### 1. Cancellation Rate = 19.9%
- Completed: 80,099 | Cancelled: 19,901
- Highest: Electronic City 20.42% | Lowest: HSR Layout 19.41%

### 2. Fare Increases With Traffic (Surge Pricing)
- Jam: Rs.396.87
- Heavy: Rs.294.81
- Medium: Rs.227.56
- Low: Rs.194.26
- Jam costs 2x Low traffic.

### 3. Whitefield & Electronic City = Highest Revenue BUT Slowest
- Whitefield: Rs.53,95,514 - Revenue Rank 1, Slowest Rank 1
- Electronic City: Rs.53,65,501 - Revenue Rank 2, Slowest Rank 2
- Marathahalli: Rs.32,73,098 - Revenue Rank 3, Slowest Rank 4
- Indiranagar: Rs.31,97,827 - Revenue Rank 4, Slowest Rank 3
- Koramangala: Rs.17,00,344 - Revenue Rank 5, Slowest Rank 6
- HSR Layout: Rs.16,83,267 - Revenue Rank 6, Slowest Rank 5

### 4. Problem Zones - CASE WHEN Analysis
- Whitefield: 61.8 mins - Critical - Need Drivers
- Electronic City: 61.6 mins - Critical - Need Drivers
- Indiranagar: 32.6 mins - Watch - Slow
- Marathahalli: 32.4 mins - Watch - Slow

### 5. Top 3 Longest Rides
- Electronic City: 95.9 mins for 24 km - Worst ride
- HSR Layout: 24.0 mins for 6 km - Best

### 6. Only 2 Zones Above Average Fare
- Whitefield: ₹406.84 | Electronic City: ₹404.91
- Overall Avg ~₹258

### 7. No Real Peak Hour (LAG Analysis)
- Every hour = 4164 rides exactly, Change = 0
- LAG proves dataset is uniform / synthetic

## 💡 Business Recommendations
1. Add driver hubs in Whitefield & Electronic City - Highest revenue + Critical delay (62 mins)
2. Reduce cancellation in Electronic City - 20.42% highest
3. Surge pricing is working - Jam = 2x fare, keep it but cap at ₹400
4. HSR & Koramangala are efficient - Use as model zones

## 🧠 Advanced SQL Used
✅ CTE, ✅ RANK(), ✅ ROW_NUMBER() + PARTITION BY, ✅ LAG(), ✅ CASE WHEN, ✅ Subquery, ✅ HAVING, ✅ Window Functions

## ⚠️ Data Limitation
Dataset is synthetic / simulated - uniform distribution across hours & zones.

## 👤 Author
REMYA
Bengaluru | SQL + Python | Data Analyst Project
