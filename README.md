# UP Mandi Price Intelligence

**Agricultural commodity price analysis for Uttar Pradesh: when crop prices rise and fall, which crops are risky, and where prices differ.**

![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

[Key Numbers](#key-numbers) · [Dashboard](#dashboard) · [Findings](#key-business-findings) · [Recommendations](#business-recommendations) · [Data Cleaning](#data-cleaning) · [How to Run](#how-to-run-the-project)

## Project Overview

This project analyses daily wholesale (mandi) prices of six crops across five districts of Uttar Pradesh, using official Agmarknet data published on data.gov.in.

It answers three business questions:

1. **Which crops have stable prices, and which are risky?**
2. **When is the best time to sell each crop, and does the pattern hold up?**
3. **How much do prices differ between districts and markets?**

**Workflow:** data download, Python cleaning, SQL Server star schema, 13 SQL business queries, statistical analysis in Python, and a three-page Power BI dashboard.

## Tech Stack

| Tool | Used for |
|---|---|
| Python (pandas, SciPy, Matplotlib) | Cleaning, statistics and charts |
| SQL Server and SSMS | Star schema and 13 analytical queries |
| Power BI | Three-page dashboard |
| Jupyter Notebook | Data exploration and statistical analysis |
| Git and GitHub | Version control |

## Key Numbers

| Item | Value |
|---|---|
| Data period | 1 Jan 2024 to 30 Nov 2026 |
| Days covered | 1,065 |
| Districts | 5 (Agra, Kanpur, Lucknow, Meerut, Varanasi) |
| Markets | 21 |
| Crops | 6 (Wheat, Rice, Mustard, Potato, Onion, Tomato) |
| Raw rows downloaded | 199,056 |
| Rows after cleaning (all crops) | 196,917 |
| Rows loaded for the six crops | 56,051 |
| Rows used in the analysis | 55,686 (365 flagged outliers excluded) |
| Price metric | Modal price, Rs per quintal |

## Dashboard

| 1. Price Trends | 2. When to Sell | 3. Where Prices Differ |
|:---:|:---:|:---:|
| ![Price Trends](screenshots/01_price_trends.png) | ![When to Sell](screenshots/02_when_to_sell.png) | ![Where Prices Differ](screenshots/03_where_prices_differ.png) |
| Latest price and variation for each crop, and a price index since Jan 2024 | Seasonal index by month, best and weakest month, and swing | Prices by district, reporting coverage, same-day market gaps |

The Power BI dashboard was built locally, and the screenshots above show the result. The "Markets vs their district average" chart on page 3 shows the result of SQL query Q11 as fixed values. The `.pbix` file is not included in this repository.

## Key Business Findings

1. **Wheat prices are relatively stable, while vegetable prices are more volatile.** Monthly average prices vary by 5.5% for Wheat, compared with 43.0% for Onion, 44.9% for Potato and 45.3% for Tomato. Rice (16.9%) and Mustard (14.6%) fall in between.

2. **Timing matters more for vegetable crops.** Tomato's best month is 188% above its worst month, followed by Onion at 98.1% and Potato at 89.5%. Best months (2024 and 2025): Onion and Potato in November, Tomato in July, Wheat in February, and Mustard and Rice in October.

3. **Seasonality explains a large share of price variation for some crops.** In a one-way ANOVA, the calendar month explains 69.8% of Tomato's daily price variation and 47.3% of Wheat's, compared with 17.8% for Rice and 17.9% for Onion (all p < 0.001). A Kruskal-Wallis test supports the result.

4. **Last year's seasonal pattern is not a reliable forecast on its own.** Using the 2024 monthly pattern to predict 2025 produced a larger average error than using the previous month's price, for all six crops. For Onion, the average error was Rs 1,186 against Rs 214. Onion's seasonal pattern repeated in only 25% of months, while Tomato's repeated in 92%.

5. **Prices changed between 2024 and 2025 (January to October).** Onion fell 31.6%, Potato 31.3% and Tomato 25.4%. Mustard rose 14.4%, Rice 6.7% and Wheat 5.6%.

6. **Market location affects selling prices.** Lucknow had the highest average price for five of the six crops, and Tomato cost 29% more there than in Agra. On the same day, the highest-priced market for Tomato averaged 115.9% above the lowest-priced one. The gap was 75.8% for Rice and 10.1% for Wheat.

## Business Recommendations

| # | Recommendation | Supporting evidence |
|---|---|---|
| 1 | Plan vegetable sales around the historically stronger months: Onion and Potato in November, Tomato in July. Treat these as tendencies, not guarantees. | Best-versus-worst month differences (Q3, Q4) |
| 2 | Compare market prices before selling vegetable crops. | Same-day market price gaps (Q9) |
| 3 | Use the previous month's price as the forecasting baseline, instead of relying only on last year's seasonal pattern. | Forecast baseline comparison |

## Data Cleaning

The raw data was explored in `notebooks/01_data_exploration.ipynb` and cleaned with `scripts/clean_data.py`.

| Data quality issue | Rows | Action taken |
|---|---:|---|
| Exact duplicate rows | 17 | Removed |
| Market names changed over time ("Agra" until Oct 2025, "Agra APMC" from Nov 2025) | 40 names became 21 markets | Names standardised |
| Records repeated after the renaming | 2,105 | First record kept |
| Impossible prices (zero, minimum above modal, modal above maximum) | 17 | Removed |
| Price outliers | 975 across all crops (365 in the six crops) | Flagged and excluded from the analysis |

Of the repeated records, 1,421 groups had different prices. Keeping the first record was a documented cleaning decision.

## SQL Business Analysis

`sql/business_analysis.sql` holds 13 queries. Each has its business question and a finding written under it. They cover:

- Monthly average price per crop
- Largest monthly price change (`LAG`)
- Best and worst month (`RANK`)
- Price swing and volatility (`STDEV`)
- The most unstable markets
- District price comparison
- 3-month moving average
- Same-day price gap between markets
- 2024 to 2025 change
- Markets against their district average (window functions)
- Reporting coverage by district
- Whether the seasonal pattern repeats

## Statistical Analysis

`notebooks/02_statistical_analysis.ipynb` covers volatility, a seasonal index, one-way ANOVA with effect size, a baseline forecast test, correlation between crops, and Kruskal-Wallis and Mann-Whitney checks.

| Seasonal index by month | Forecast error in 2025 |
|:---:|:---:|
| ![Seasonality](screenshots/stats_seasonality.png) | ![Baseline](screenshots/stats_baseline.png) |

## ETL Pipeline

`scripts/etl_pipeline.py` checks whether the files in `data/raw/` have changed:

- If files are new or changed, it runs the cleaning script and reloads the SQL Server tables.
- If nothing changed, it does nothing.

Downloading new data from data.gov.in is still a manual step.

```mermaid
flowchart TD
    A[data.gov.in CSV downloads] --> B[Python cleaning]
    B --> C[(SQL Server star schema)]
    C --> D[13 SQL queries]
    B --> E[Statistics notebook]
    C --> F[Power BI dashboard]
```

**Database design:** a star schema with one fact table (`fact_prices`) and three dimension tables (`dim_commodity`, `dim_market`, `dim_date`).

## Project Structure

```text
Agricultural-Commodity-Price-Analysis/
│
├── notebooks/
│   ├── 01_data_exploration.ipynb
│   └── 02_statistical_analysis.ipynb
│
├── scripts/
│   ├── clean_data.py
│   ├── load_to_sqlserver.py
│   └── etl_pipeline.py
│
├── sql/
│   └── business_analysis.sql
│
├── screenshots/
│   ├── 01_price_trends.png
│   ├── 02_when_to_sell.png
│   ├── 03_where_prices_differ.png
│   ├── stats_volatility.png
│   ├── stats_seasonality.png
│   ├── stats_baseline.png
│   └── stats_correlation.png
│
├── requirements.txt
├── .gitignore
└── README.md
```

Raw data, cleaned data and the Power BI file are not included in the repository.

## How to Run the Project

1. Clone the repository:
   ```bash
   git clone https://github.com/AdityaSakhuja18/Agricultural-Commodity-Price-Analysis.git
   cd Agricultural-Commodity-Price-Analysis
   ```
2. Install the libraries:
   ```bash
   pip install -r requirements.txt
   ```
3. Download the CSV files for the districts from [data.gov.in](https://www.data.gov.in/) (dataset: "Variety-wise Daily Market Prices Data of Commodity") and put them in `data/raw/`.
4. Make sure SQL Server is running. If your server is not `localhost\SQLEXPRESS`, change it at the top of `scripts/load_to_sqlserver.py`. Then run:
   ```bash
   python scripts/etl_pipeline.py
   ```
5. Run `sql/business_analysis.sql` in SQL Server Management Studio.
6. Open the notebooks to see the data exploration and the statistics.

## Project Limitations

- The analysis covers five districts and 21 markets, not all of Uttar Pradesh.
- Reporting thins out from Nov 2025 to Feb 2026 (436 to 971 records a month, against 1,300 to 2,100 in other months).
- Meerut and Varanasi report on fewer days (about 62% and 66%, against 95% for Agra), so their results are less certain.
- Varieties and grades are mixed, which inflates Rice volatility and the same-day market gaps.
- Seasonality uses only two years (2024 and 2025). Rice and Mustard also rise over the period.
- Daily prices follow each other, so ANOVA p-values overstate certainty. The share of variance explained is the better number.
- Modal price is not necessarily what a farmer receives.

## Data Source

Agmarknet, via the Open Government Data Platform India ([data.gov.in](https://www.data.gov.in/)). Check the dataset page for licence terms.

## Author

**Aditya Sakhuja**
[GitHub](https://github.com/AdityaSakhuja18)
