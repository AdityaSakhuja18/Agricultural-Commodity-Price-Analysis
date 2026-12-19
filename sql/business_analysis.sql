-- =====================================================
-- business_analysis.sql
-- UP MANDI PRICE ANALYSIS (SQL Server)
-- =====================================================
-- NOTES
-- * Outliers are excluded with is_outlier = 0.
-- * Prices are modal prices in rupees (Rs) per quintal.
-- * Nov 2025 to Feb 2026 has far fewer reports, so those months are less reliable.
-- * Q3, Q4 and Q10 use 2024 and 2025 only, because 2026 is a partial year.
-- =====================================================

USE mandi_bi;
GO

-- Q1. What is the average price of each crop in each month?
SELECT
    c.commodity,
    d.[year],
    d.[month],
    ROUND(AVG(f.modal_price), 0) AS avg_modal_price,
    COUNT(*)                     AS records
FROM fact_prices f
JOIN dim_commodity c ON f.commodity_id = c.commodity_id
JOIN dim_date d      ON f.date_id = d.date_id
WHERE f.is_outlier = 0
GROUP BY c.commodity, d.[year], d.[month]
ORDER BY c.commodity, d.[year], d.[month];

-- FINDING: Wheat is the most stable crop, staying between Rs2,338 and Rs2,914 per quintal over the 35 months, while Tomato swings between Rs653 (Mar 2025) and Rs4,032 (Oct 2024). Onion (Rs1,045 to Rs3,696) and Potato (Rs583 to Rs2,067) also move widely, and Mustard climbs from Rs5,211 (May 2024) to Rs9,133 (Nov 2026). Nov 2025 to Feb 2026 has far fewer records (for example 32 for Mustard in Feb 2026), so those months are less reliable.

-- Q2. Which month-to-month price change is the biggest for each crop?
WITH monthly AS (
    SELECT c.commodity, d.[year], d.[month], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, d.[year], d.[month]
),
changes AS (
    SELECT commodity, [year], [month], avg_price,
           LAG(avg_price) OVER (PARTITION BY commodity ORDER BY [year], [month]) AS prev_price
    FROM monthly
),
ranked AS (
    SELECT commodity, [year], [month], avg_price, prev_price,
           100.0 * (avg_price - prev_price) / prev_price AS change_pct,
           ROW_NUMBER() OVER (PARTITION BY commodity
                              ORDER BY ABS((avg_price - prev_price) / prev_price) DESC) AS rn
    FROM changes
    WHERE prev_price IS NOT NULL
)
SELECT commodity, [year], [month],
       ROUND(prev_price, 0) AS prev_month_price,
       ROUND(avg_price, 0)  AS avg_price,
       ROUND(change_pct, 1) AS change_pct
FROM ranked
WHERE rn = 1
ORDER BY commodity;

-- FINDING: Tomato had the largest one-month jump, up 177.1% in Jul 2024 (Rs1,324 to Rs3,670), followed by Potato (+55.0%, Mar 2024) and Onion (+51.0%, Sep 2026). Wheat's biggest move was a 12.4% fall in Apr 2025, smaller than any vegetable's jump. The Rice result (+20.1%, Feb 2026) falls in the thin reporting period (54 records), so it should be treated with caution.

-- Q3. In which month is each crop's price highest and lowest (2024 and 2025)?
WITH by_month AS (
    SELECT c.commodity, d.[month], d.month_name, AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0 AND d.[year] IN (2024, 2025)
    GROUP BY c.commodity, d.[month], d.month_name
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY commodity ORDER BY avg_price DESC) AS high_rank,
           RANK() OVER (PARTITION BY commodity ORDER BY avg_price ASC)  AS low_rank
    FROM by_month
)
SELECT commodity,
       CASE WHEN high_rank = 1 THEN 'Highest' ELSE 'Lowest' END AS price_type,
       month_name,
       ROUND(avg_price, 0) AS avg_price
FROM ranked
WHERE high_rank = 1 OR low_rank = 1
ORDER BY commodity, price_type;

-- FINDING: Onion and Potato both peak in November (Rs2,707 and Rs1,633) and are lowest in May (Rs1,367) and February (Rs862), so late autumn is the best time to sell them. Tomato peaks in July (Rs3,112) and is lowest in January (Rs1,080). Wheat is highest in February (Rs2,742) and lowest in May (Rs2,406). This uses only 2024 and 2025, so it shows two years of pattern, not a long-run rule.

-- Q4. How much does each crop's price swing between its lowest and highest month?
WITH by_month AS (
    SELECT c.commodity, d.[month], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0 AND d.[year] IN (2024, 2025)
    GROUP BY c.commodity, d.[month]
)
SELECT commodity,
       ROUND(MIN(avg_price), 0) AS lowest_month_price,
       ROUND(MAX(avg_price), 0) AS highest_month_price,
       ROUND(100.0 * (MAX(avg_price) - MIN(avg_price)) / MIN(avg_price), 1) AS swing_pct
FROM by_month
GROUP BY commodity
ORDER BY swing_pct DESC;

-- FINDING: Tomato's best month is 188.0% above its worst month, Onion's is 98.1% above and Potato's is 89.5% above. The grains and oilseeds are much steadier: Mustard 16.9%, Wheat 14.0% and Rice 9.4%. Timing the sale matters far more for vegetables than for grains.

-- Q5. Which crop has the most volatile price (variation of monthly average prices)?
WITH monthly AS (
    SELECT c.commodity, d.[year], d.[month], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, d.[year], d.[month]
)
SELECT commodity,
       ROUND(AVG(avg_price), 0) AS mean_price,
       ROUND(STDEV(avg_price), 0) AS std_dev,
       ROUND(100.0 * STDEV(avg_price) / AVG(avg_price), 1) AS coefficient_of_variation_pct
FROM monthly
GROUP BY commodity
ORDER BY coefficient_of_variation_pct DESC;

-- FINDING: Tomato (coefficient of variation 45.3%), Potato (44.9%) and Onion (43.0%) are about three times as volatile as Rice (16.9%) and Mustard (14.6%), and eight times as volatile as Wheat (5.5%). Wheat is the safest crop for price stability. The Mustard and Rice figures also include their upward price trend over the period, not only month-to-month swings.

-- Q6. Which 3 markets have the most unstable prices for each crop?
WITH market_vol AS (
    SELECT c.commodity, m.market, m.district,
           COUNT(*) AS records,
           100.0 * STDEV(f.modal_price) / AVG(f.modal_price) AS cv_pct
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_market m    ON f.market_id = m.market_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, m.market, m.district
    HAVING COUNT(*) >= 100
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY commodity ORDER BY cv_pct DESC) AS rk
    FROM market_vol
)
SELECT commodity, market, district, records, ROUND(cv_pct, 1) AS cv_pct, rk
FROM ranked
WHERE rk <= 3
ORDER BY commodity, rk;

-- FINDING: The most unstable markets are Uttaripura (Kanpur) for Tomato (57.5%) and Potato (49.8%) and Khairagarh (Agra) for Onion (51.0%). For Wheat, even the most unstable markets vary only about 7.3% to 7.5%. Rice shows 34.9% to 39.6% inside single markets, which probably reflects different rice varieties sold in the same market and not real instability, so I do not treat the Rice ranking as reliable.

-- Q7. How do the 5 districts compare on average price for each crop?
SELECT c.commodity, m.district,
       ROUND(AVG(f.modal_price), 0) AS avg_modal_price,
       COUNT(*) AS records
FROM fact_prices f
JOIN dim_commodity c ON f.commodity_id = c.commodity_id
JOIN dim_market m    ON f.market_id = m.market_id
WHERE f.is_outlier = 0
GROUP BY c.commodity, m.district
ORDER BY c.commodity, avg_modal_price DESC;

-- FINDING: Lucknow has the highest average price for Mustard (Rs6,669), Onion (Rs2,156), Potato (Rs1,318), Rice (Rs3,668) and Tomato (Rs2,245). Agra has the lowest average for Onion (Rs1,860), Potato (Rs1,018) and Tomato (Rs1,741), so Lucknow is about 29% higher than Agra for both Potato and Tomato. Wheat prices are close across districts (Rs2,500 to Rs2,603). District averages mix different markets, varieties and numbers of records, so these are indications and not exact price gaps.

-- Q8. What is each crop's 3-month moving average?
WITH monthly AS (
    SELECT c.commodity, d.[year], d.[month], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, d.[year], d.[month]
)
SELECT commodity, [year], [month],
       ROUND(avg_price, 0) AS avg_price,
       ROUND(AVG(avg_price) OVER (PARTITION BY commodity
                                  ORDER BY [year], [month]
                                  ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m
FROM monthly
ORDER BY commodity, [year], [month];

-- FINDING: The 3-month moving average smooths the spikes and shows the direction. Tomato's Jul 2024 spike (Rs3,670) becomes Rs2,100 and its smoothed peak is Rs3,220 in Nov 2024. Potato falls from a smoothed Rs2,034 (Sep 2024) to Rs584 (Jul 2026), Mustard rises to Rs8,401 by Nov 2026, and Wheat stays between about Rs2,366 and Rs2,877.

-- Q9. How different are prices between markets on the same day (days with 3 or more markets)?
WITH daily AS (
    SELECT c.commodity, f.date_id,
           COUNT(DISTINCT f.market_id) AS markets,
           MAX(f.modal_price) AS highest,
           MIN(f.modal_price) AS lowest
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, f.date_id
    HAVING COUNT(DISTINCT f.market_id) >= 3
)
SELECT commodity,
       COUNT(*) AS days_compared,
       ROUND(AVG(highest - lowest), 0) AS avg_gap_rupees,
       ROUND(AVG(100.0 * (highest - lowest) / lowest), 1) AS avg_gap_pct
FROM daily
GROUP BY commodity
ORDER BY avg_gap_pct DESC;

-- FINDING: On the same day, the highest-priced market for Tomato is on average 115.9% above the lowest-priced one (a gap of Rs1,246), for Rice 75.8%, and for Onion and Potato about 62.1%. Wheat has the smallest gap, 10.1% (Rs244). Big same-day gaps for vegetables suggest a trader can gain by choosing the market. These gaps compare all varieties and grades together, so they are an upper estimate.

-- Q10. How did each crop's average price change from 2024 to 2025 (Jan to Oct, same months)?
WITH yearly AS (
    SELECT c.commodity, d.[year], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0 AND d.[year] IN (2024, 2025) AND d.[month] <= 10
    GROUP BY c.commodity, d.[year]
)
SELECT a.commodity,
       ROUND(a.avg_price, 0) AS price_2024,
       ROUND(b.avg_price, 0) AS price_2025,
       ROUND(100.0 * (b.avg_price - a.avg_price) / a.avg_price, 1) AS change_pct
FROM yearly a
JOIN yearly b ON a.commodity = b.commodity AND a.[year] = 2024 AND b.[year] = 2025
ORDER BY change_pct DESC;

-- FINDING: Between Jan to Oct 2024 and Jan to Oct 2025, the vegetables got cheaper: Onion -31.6%, Potato -31.3% and Tomato -25.4%. Mustard (+14.4%), Rice (+6.7%) and Wheat (+5.6%) rose. Comparing the same months avoids the thin Nov 2025 to Feb 2026 reporting period.

-- Q11. Which markets report higher or lower prices than their district average?
WITH market_avg AS (
    SELECT c.commodity, m.district, m.market,
           SUM(f.modal_price) AS total_price,
           COUNT(*)           AS records
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_market m    ON f.market_id = m.market_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, m.district, m.market
    HAVING COUNT(*) >= 100
),
with_district AS (
    SELECT commodity, district, market,
           total_price / records AS market_price,
           SUM(total_price) OVER (PARTITION BY commodity, district)
             / SUM(records) OVER (PARTITION BY commodity, district) AS district_price
    FROM market_avg
),
gaps AS (
    SELECT district, market, commodity,
           100.0 * (market_price - district_price) / district_price AS gap_pct
    FROM with_district
)
SELECT district, market,
       COUNT(*)                                       AS crops_compared,
       SUM(CASE WHEN gap_pct > 0 THEN 1 ELSE 0 END)   AS crops_above_district,
       ROUND(AVG(gap_pct), 1)                         AS avg_gap_pct
FROM gaps
GROUP BY district, market
HAVING COUNT(*) >= 3
ORDER BY avg_gap_pct DESC;

-- FINDING: Fatehpur Sikri (Agra) has the highest average price gap at 9.7% above its district average, followed by Achnera (7.3%) and Agra market (7.1%). Fatehabad (Agra) has the lowest gap at 17.6% below its district average, followed by Mawana (Meerut) at 17.3% below. Out of the 17 markets analysed, 9 report average prices above their district benchmark, while 8 report prices below it, highlighting significant price differences between markets within the same district.

-- Q12. On how many of the 1,065 days does each crop have price reports in each district?
WITH reported AS (
    SELECT c.commodity, m.district, f.date_id
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_market m    ON f.market_id = m.market_id
    WHERE f.is_outlier = 0
    GROUP BY c.commodity, m.district, f.date_id
),
total AS (
    SELECT COUNT(*) AS total_days FROM dim_date
)
SELECT r.commodity, r.district,
       COUNT(*) AS days_reported,
       ROUND(100.0 * COUNT(*) / t.total_days, 1) AS pct_days_covered
FROM reported r
CROSS JOIN total t
GROUP BY r.commodity, r.district, t.total_days
ORDER BY pct_days_covered DESC;

-- FINDING:Agra has the highest reporting coverage, with Potato at 99.8%, Tomato at 99.4% and Onion at 98.4%. In contrast, Meerut has the lowest coverage for Mustard (43.1%) and Rice (49.4%). Mustard shows particularly large reporting differences across districts, ranging from 43.1% in Meerut to 94.6% in Agra. These gaps highlight uneven data availability across districts and commodities, which should be considered when comparing prices.

-- Q13. Does each crop's seasonal pattern repeat in 2024 and 2025?
WITH monthly AS (
    SELECT c.commodity, d.[year], d.[month], AVG(f.modal_price) AS avg_price
    FROM fact_prices f
    JOIN dim_commodity c ON f.commodity_id = c.commodity_id
    JOIN dim_date d      ON f.date_id = d.date_id
    WHERE f.is_outlier = 0 AND d.[year] IN (2024, 2025)
    GROUP BY c.commodity, d.[year], d.[month]
),
indexed AS (
    SELECT commodity, [year], [month],
           100.0 * avg_price / AVG(avg_price) OVER (PARTITION BY commodity, [year]) AS seasonal_index
    FROM monthly
)
SELECT a.commodity,
       COUNT(*) AS months_compared,
       SUM(CASE WHEN (a.seasonal_index >= 100 AND b.seasonal_index >= 100)
                  OR (a.seasonal_index < 100  AND b.seasonal_index < 100)
                THEN 1 ELSE 0 END) AS months_same_side,
       ROUND(100.0 * SUM(CASE WHEN (a.seasonal_index >= 100 AND b.seasonal_index >= 100)
                                OR (a.seasonal_index < 100  AND b.seasonal_index < 100)
                              THEN 1 ELSE 0 END) / COUNT(*), 0) AS pct_months_repeating
FROM indexed a
JOIN indexed b ON a.commodity = b.commodity AND a.[month] = b.[month]
              AND a.[year] = 2024 AND b.[year] = 2025
GROUP BY a.commodity
ORDER BY pct_months_repeating DESC;

-- FINDING:Tomato shows the strongest seasonal consistency, with 92% of months remaining on the same side of the annual average in both 2024 and 2025. Mustard and Rice follow with 83% consistency, while Potato records 58% and Wheat 50%. Onion has the lowest consistency at just 25%, indicating considerable variation in its seasonal price pattern between the two years. Tomato therefore shows the most repeatable seasonal behaviour, while Onion has the least.