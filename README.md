# UP Mandi Price Intelligence

**Agricultural commodity price analysis for Uttar Pradesh: when crop prices rise and fall, which crops are risky, and where prices differ.**

![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

## Project Overview

This project analyses daily wholesale (mandi) prices of six crops across five districts of Uttar Pradesh, using official Agmarknet data published on data.gov.in.

It answers three key business questions:

1. **Which crops have stable prices, and which are risky?**
2. **When is the best time to sell each crop, and does the pattern hold up?**
3. **How much do prices differ between districts and markets?**

**Project workflow:** Data collection, Python data cleaning, SQL Server star schema, 13 SQL business queries, statistical analysis in Python, and a three-page Power BI dashboard.

## Key Numbers

| Item | Value |
|---|---|
| Data period | 1 Jan 2024 – 30 Nov 2026 |
| Days covered | 1,065 |
| Districts | 5 |
| Markets | 21 |
| Crops | 6 |
| Raw rows downloaded | 199,056 |
| Rows after cleaning (all crops) | 196,917 |
| Rows loaded for six crops | 56,051 |
| Rows used in analysis | 55,686 |
| Flagged outliers excluded | 365 |
| Price metric | Modal Price (Rs per quintal) |

**Districts:** Agra, Kanpur, Lucknow, Meerut and Varanasi.

**Crops:** Wheat, Rice, Mustard, Potato, Onion and Tomato.

## Dashboard

The project includes a three-page Power BI dashboard.

| 1. Price Trends | 2. When to Sell | 3. Where Prices Differ |
|:---:|:---:|:---:|
| ![Price Trends](screenshots/01_price_trends.png) | ![When to Sell](screenshots/02_when_to_sell.png) | ![Where Prices Differ](screenshots/03_where_prices_differ.png) |

The interactive Power BI dashboard was developed locally. Dashboard screenshots are included in this repository to showcase the analysis and visualizations. The `.pbix` file is not included.

## Key Business Findings

1. **Wheat prices are relatively stable, while vegetable prices are more volatile.** Monthly average prices vary by 5.5% for Wheat, compared with 43.0% for Onion, 44.9% for Potato and 45.3% for Tomato. Rice (16.9%) and Mustard (14.6%) fall in between.

2. **Timing matters more for vegetable crops.** Tomato's best month is 188% above its worst month, followed by Onion at 98.1% and Potato at 89.5%. Best-performing months (2024 and 2025): Onion and Potato in November, Tomato in July, Wheat in February, and Mustard and Rice in October.

3. **Seasonality explains a substantial share of price variation for some crops.** One-way ANOVA shows that calendar month explains 69.8% of Tomato's daily price variation and 47.3% of Wheat's, compared with 17.8% for Rice and 17.9% for Onion (all p < 0.001). Kruskal-Wallis testing supports the findings.

4. **Historical seasonal patterns are not reliable forecasts on their own.** Using 2024 monthly patterns to predict 2025 produced larger errors than using the previous month's price for all six crops. For Onion, the errors were Rs 1,186 versus Rs 214. Onion's seasonal pattern repeated in only 25% of months, while Tomato's repeated in 92%.

5. **Prices changed between 2024 and 2025 (January to October).** Onion decreased by 31.6%, Potato by 31.3% and Tomato by 25.4%. Mustard increased by 14.4%, Rice by 6.7% and Wheat by 5.6%.

6. **Market location affects selling prices.** Lucknow recorded the highest average price for five of the six crops. Tomato prices there were 29% higher than in Agra. On the same day, the highest-priced market for Tomato averaged 115.9% more than the lowest-priced market. The corresponding gap for Rice was 75.8% and Wheat was 10.1%.

## Business Recommendations

| # | Recommendation | Supporting Evidence |
|---|---|---|
| 1 | Plan vegetable sales around historically stronger months: Onion and Potato in November, Tomato in July. Treat these as tendencies, not guarantees. | Best-versus-worst month price differences (Q3, Q4) |
| 2 | Compare market prices before selling vegetable crops. | Same-day market price differences (Q9) |
| 3 | Use the previous month's price as a forecasting baseline instead of relying only on the previous year's seasonal pattern. | Forecast baseline comparison |

## Data Cleaning

The raw data was explored in `notebooks/01_data_exploration.ipynb` and cleaned using `scripts/clean_data.py`.

| Data Quality Issue | Rows / Records | Action Taken |
|---|---:|---|
| Exact duplicate rows | 17 | Removed |
| Market names changed over time | 40 names standardised to 21 markets | Standardised market names |
| Records repeated after market renaming | 2,105 | First record retained |
| Impossible prices (zero, minimum above modal, modal above maximum) | 17 | Removed |
| Price outliers | 975 across all crops; 365 in selected crops | Flagged and excluded from analysis |

For repeated records after market renaming, 1,421 groups had different prices. Retaining the first record was a documented data-cleaning decision.

## SQL Business Analysis

The file `sql/business_analysis.sql` contains 13 business-focused SQL queries, each addressing a practical analytical question.

The analysis includes:

- Monthly average commodity prices.
- Largest monthly price changes using `LAG()`.
- Best and worst performing months using `RANK()`.
- Monthly price swings.
- Price volatility using `STDEV()`.
- Identification of unstable markets.
- District-level price comparisons.
- Three-month moving averages.
- Same-day market price differences.
- Year-over-year price comparisons.
- Market prices against district averages using window functions.
- Market reporting coverage.
- Seasonal pattern consistency.

## Statistical Analysis

Statistical analysis was performed in `notebooks/02_statistical_analysis.ipynb`.

Techniques used:

- Price volatility analysis.
- Seasonal index calculation.
- One-way ANOVA with effect size.
- Forecast baseline comparison.
- Correlation analysis between crops.
- Kruskal-Wallis test.
- Mann-Whitney U test.

These techniques helped evaluate price stability, seasonal differences, statistical significance and the reliability of historical price patterns.

## ETL Pipeline

The project includes a Python-based ETL pipeline.

`scripts/etl_pipeline.py` checks whether raw files in `data/raw/` have changed.

- If new or modified files are detected, the pipeline runs the cleaning script.
- Cleaned data is then loaded into SQL Server.
- If no changes are detected, the pipeline skips unnecessary processing.

Downloading updated data from data.gov.in is currently a manual step.

### Project Workflow

```mermaid
flowchart TD
    A[data.gov.in CSV Downloads] --> B[Python Data Cleaning]
    B --> C[(SQL Server Star Schema)]
    C --> D[13 SQL Business Queries]
    B --> E[Statistical Analysis in Python]
    C --> F[Power BI Dashboard]
```

**Database design:** A star schema consisting of one fact table (`fact_prices`) and three dimension tables (`dim_commodity`, `dim_market` and `dim_date`).

## Project Structure

```text
UP-Mandi-Price-Intelligence/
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
│   └── [statistical analysis screenshots]
│
├── requirements.txt
├── .gitignore
└── README.md
```

**Note:** Raw datasets, cleaned datasets and the Power BI `.pbix` file are excluded from this GitHub repository.

## How to Run the Project

1. Clone the repository:

   ```bash
   git clone https://github.com/AdityaSakhuja18/Agricultural-Commodity-Price-Analysis.git
   ```

2. Navigate to the project directory:

   ```bash
   cd Agricultural-Commodity-Price-Analysis
   ```

3. Install the required Python libraries:

   ```bash
   pip install -r requirements.txt
   ```

4. Download the relevant CSV files from [data.gov.in](https://www.data.gov.in/) using the Agmarknet variety-wise daily market prices dataset and place them inside `data/raw/`.

5. Ensure SQL Server is running, configure the server connection in `scripts/load_to_sqlserver.py` if required, and execute:

   ```bash
   python scripts/etl_pipeline.py
   ```

6. Execute `sql/business_analysis.sql` in SQL Server Management Studio (SSMS).

7. Open the Jupyter notebooks to explore the data exploration and statistical analysis.

**Note:** The Power BI dashboard file is not included in this repository. Dashboard screenshots are available in the `screenshots/` folder.

## Project Limitations

- The analysis covers five selected districts and 21 markets, not all of Uttar Pradesh.
- Market reporting decreases between November 2025 and February 2026.
- Meerut and Varanasi have fewer reporting days, making their results less certain.
- Different crop varieties and grades may affect price comparisons and volatility.
- Seasonal analysis uses only two years (2024 and 2025).
- Daily prices are time-dependent, so ANOVA p-values may overstate statistical certainty. Effect sizes provide additional context.
- Modal market prices do not necessarily represent the actual price received by individual farmers.

## Data Source

**Agmarknet – Variety-wise Daily Market Prices Data**

Source: [Open Government Data Platform India – data.gov.in](https://www.data.gov.in/)

## Author

**Aditya Sakhuja**

[GitHub Profile](https://github.com/AdityaSakhuja18)  
[Project Repository](https://github.com/AdityaSakhuja18/Agricultural-Commodity-Price-Analysis)
