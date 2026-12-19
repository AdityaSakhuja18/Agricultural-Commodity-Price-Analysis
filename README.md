<div align="center">

# 🌾 UP Mandi Price Intelligence

**Agricultural commodity price analysis for Uttar Pradesh: when crop prices rise and fall, which crops are risky, and where prices differ.**

![Python](https://img.shields.io/badge/Python-3.x-3776AB?logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebooks-F37626?logo=jupyter&logoColor=white)

[Key Numbers](#-key-numbers) · [Dashboard](#-power-bi-dashboard) · [Findings](#-key-business-findings) · [Statistics](#-statistical-analysis) · [Data Cleaning](#-data-cleaning) · [Run it](#-installation-and-setup)

</div>

---

## 📌 Project Overview

This project analyses daily wholesale (mandi) prices of **six crops** across **five districts** of Uttar Pradesh, using official Agmarknet data published on data.gov.in. It answers three business questions:

1. **Which crops have stable prices, and which are risky?**
2. **When is the best time to sell each crop, and does the pattern hold up?**
3. **How much do prices differ between districts and markets?**

It covers the full analytics workflow: data cleaning in Python, a SQL Server star schema, 13 SQL analyses, statistical tests in Python, a re-runnable ETL pipeline, and a 3-page Power BI dashboard.

---

## 🔢 Key Numbers

| Item | Value |
|---|---|
| Data period | 1 Jan 2024 to 30 Nov 2026 (1,065 days) |
| Districts | 5 (Agra, Kanpur, Lucknow, Meerut, Varanasi) |
| Markets | 21 |
| Crops | 6 (Wheat, Rice, Mustard, Potato, Onion, Tomato) |
| Raw rows downloaded | 199,056 |
| Rows after cleaning (all crops) | 196,917 |
| Rows loaded for the six crops | 56,051 |
| Rows used in the analysis | 55,686 (365 flagged outliers excluded) |
| Price metric | Modal price, Rs per quintal |

---

## 💡 Key Business Findings

<details open>
<summary><b>1. Wheat is stable, vegetables are volatile</b></summary>

- Monthly average prices vary by **5.5%** for Wheat, against **43.0%** for Onion, **44.9%** for Potato and **45.3%** for Tomato.
- Rice (16.9%) and Mustard (14.6%) sit in between.
</details>

<details open>
<summary><b>2. Timing matters most for vegetables</b></summary>

- Tomato's best month is **188%** above its worst month, Onion's is 98.1% and Potato's is 89.5%.
- Wheat (14.0%), Mustard (16.9%) and Rice (9.4%) vary far less.
- Best months (2024 and 2025): Onion and Potato in November, Tomato in July, Wheat in February, Mustard and Rice in October.
</details>

<details open>
<summary><b>3. Last year's seasonal pattern is not a reliable forecast</b></summary>

- Using the 2024 monthly pattern to predict 2025 gave a larger average error than using the previous month's price, **for all six crops** (Onion: Rs 1,186 against Rs 214).
- Onion's seasonal pattern repeated in only 25% of months, Tomato's in 92%.
</details>

<details>
<summary><b>4. Prices fell for vegetables and rose for grains between 2024 and 2025</b></summary>

| Crop | Change (Jan to Oct, 2024 to 2025) |
|---|---|
| Onion | -31.6% |
| Potato | -31.3% |
| Tomato | -25.4% |
| Mustard | +14.4% |
| Rice | +6.7% |
| Wheat | +5.6% |

</details>

<details>
<summary><b>5. Where you sell matters</b></summary>

- Lucknow has the highest average price for 5 of the 6 crops. Tomato costs **29% more** in Lucknow than in Agra.
- On the same day, the highest-priced market for Tomato is on average **115.9%** above the lowest (Rice 75.8%, Onion and Potato 62.1%, Wheat 10.1%).
</details>

### ✅ Recommendations

| # | Action | Why |
|---|---|---|
| 1 | **Plan vegetable sales around the stronger months:** Onion and Potato in November, Tomato in July. Treat these as tendencies, not guarantees. | Best versus worst month difference of 90% to 188% (Q3, Q4) |
| 2 | **Compare market prices before selling vegetables.** | Same-day gaps of 62% to 116% between markets (Q9) |
| 3 | **Use the previous month's price as the forecasting baseline,** not only last year's pattern. | The seasonal pattern lost the baseline test for all six crops |

---

## 📈 Power BI Dashboard

Three pages with the same sidebar and colour theme. The `.pbix` file is not included in this repository.

| 1. Price Trends | 2. When to Sell | 3. Where Prices Differ |
|:---:|:---:|:---:|
| ![Price Trends](screenshots/01_price_trends.png) | ![When to Sell](screenshots/02_when_to_sell.png) | ![Where Prices Differ](screenshots/03_where_prices_differ.png) |
| Latest price and variation per crop, and a price index since Jan 2024 | Seasonal index by month, best and weakest month, and swing | Prices by district, reporting coverage, and same-day market gaps |

The "Markets vs their district average" chart on page 3 shows the result of SQL query Q11 as fixed values, so it does not change with filters.

---

## 🏗️ Project Architecture

```mermaid
flowchart TD
    A[data.gov.in CSV downloads] --> B[Python cleaning]
    B --> C[(SQL Server star schema)]
    C --> D[13 SQL queries]
    B --> E[Statistics notebook]
    C --> F[Power BI dashboard]
```

**Database design:** a star schema with one fact table (`fact_prices`) and three dimension tables (`dim_commodity`, `dim_market`, `dim_date`).

---

## 🧰 Technology Stack

| Technology | Purpose |
|---|---|
| Python (pandas, SciPy, Matplotlib) | Cleaning, statistics and charts |
| SQLAlchemy, pyodbc | Loading data into SQL Server |
| SQL Server and SSMS | Star schema and analytical queries |
| Jupyter Notebook | Data exploration and statistical analysis |
| Power BI | Interactive dashboard |
| Git and GitHub | Version control |

---

## 📁 Project Structure

<details>
<summary><b>Click to expand</b></summary>

```text
Agricultural-Commodity-Price-Analysis/
│
├── notebooks/
│   ├── 01_data_exploration.ipynb
│   └── 02_statistical_analysis.ipynb
│
├── scripts/
│   ├── clean_data.py            # Cleaning and validation
│   ├── load_to_sqlserver.py     # Builds the star schema
│   └── etl_pipeline.py          # Runs both steps when data changes
│
├── sql/
│   └── business_analysis.sql    # 13 queries with findings
│
├── screenshots/
├── data/                        # Not on GitHub (raw and cleaned files)
├── requirements.txt
├── .gitignore
└── README.md
```

</details>

---

## 🗂️ Dataset

**Agmarknet: Variety-wise Daily Market Prices Data of Commodity**, published on the Open Government Data Platform India (data.gov.in). Each row is one market, one crop, one day, with minimum, maximum and modal price.

> The dataset is not included in this repository. Download the CSV files for the districts from data.gov.in and place them in `data/raw/`. Check the dataset page for licence terms.

---

## 🧹 Data Cleaning

The raw data was explored in `notebooks/01_data_exploration.ipynb` and cleaned with `scripts/clean_data.py`.

| Issue | Rows | Action |
|---|---:|---|
| Exact duplicate rows | 17 | Removed |
| Market names changed over time ("Agra" until Oct 2025, "Agra APMC" from Nov 2025) | 40 names became 21 markets | Names standardised |
| Records repeated after the renaming | 2,105 | First record kept |
| Impossible prices (zero, minimum above modal, modal above maximum) | 17 | Removed |
| Price outliers | 975 across all crops (365 in the six crops) | Flagged, excluded from the analysis |

> For the repeated records, 1,421 groups had different prices. Keeping the first record is a documented cleaning decision.

---

## ⚙️ ETL Pipeline

`scripts/etl_pipeline.py` checks whether the files in `data/raw/` have changed.

| Situation | What happens |
|---|---|
| New or changed files | Cleans the data and rebuilds the SQL Server tables |
| Nothing changed | Does nothing |

Downloading new data from data.gov.in is still a manual step.

---

## 🧮 SQL Business Analysis

<details>
<summary><b>The 13 analytical questions</b></summary>

| No. | Business analysis |
|---|---|
| Q1 | Average price of each crop by month |
| Q2 | Biggest month-to-month price change per crop |
| Q3 | Highest and lowest priced month per crop |
| Q4 | Price swing between best and worst month |
| Q5 | Which crop has the most volatile price |
| Q6 | The most unstable markets per crop |
| Q7 | District price comparison |
| Q8 | 3-month moving average |
| Q9 | Same-day price gap between markets |
| Q10 | Price change from 2024 to 2025 |
| Q11 | Markets above or below their district average |
| Q12 | Reporting coverage by district |
| Q13 | Does the seasonal pattern repeat in both years |

</details>

**SQL concepts used:** joins, CTEs, window functions (`LAG`, `RANK`, `ROW_NUMBER`, moving average), `STDEV`, `CASE`, `HAVING`, self-joins.

File: `sql/business_analysis.sql` (each query has its question and a finding)

---

## 📊 Statistical Analysis

`notebooks/02_statistical_analysis.ipynb` tests whether the patterns are real.

| Crop | Monthly variation | Share explained by month | Seasonal forecast error | Last-month forecast error |
|---|---:|---:|---:|---:|
| Wheat | 5.5% | 47.3% | Rs 181 | Rs 56 |
| Rice | 16.9% | 17.8% | Rs 193 | Rs 55 |
| Mustard | 14.6% | 38.7% | Rs 791 | Rs 143 |
| Potato | 44.9% | 28.5% | Rs 647 | Rs 147 |
| Onion | 43.0% | 17.9% | Rs 1,186 | Rs 214 |
| Tomato | 45.3% | 69.8% | Rs 765 | Rs 550 |

<details>
<summary><b>Methods and charts</b></summary>

- **One-way ANOVA** on daily average prices by calendar month: all p < 0.001, with the share of variance explained as effect size. A **Kruskal-Wallis** test gives the same result.
- **Baseline test:** the 2024 monthly pattern is used to predict 2025, and compared with "same as last month".
- **Mann-Whitney U test** for the 2024 to 2025 price changes.
- **Correlation** between crops (Spearman): prices of different crops mostly move independently.

| Seasonal index by month | Forecast error in 2025 |
|:---:|:---:|
| ![Seasonality](screenshots/stats_seasonality.png) | ![Baseline](screenshots/stats_baseline.png) |

</details>

---

## ⚠️ Project Limitations

- The analysis covers five districts and 21 markets, not all of Uttar Pradesh.
- Reporting thins out from Nov 2025 to Feb 2026 (436 to 971 records a month, against 1,300 to 2,100 in other months).
- Meerut and Varanasi report on fewer days (about 62% and 66%, against 95% for Agra), so their results are less certain.
- Varieties and grades are mixed, which inflates Rice volatility and the same-day market gaps.
- Seasonality uses only two years (2024 and 2025). Rice and Mustard also rise over the period.
- Daily prices follow each other, so ANOVA p-values overstate certainty. The share of variance explained is the better number.
- Modal price is not necessarily what a farmer receives.

---

## 🚀 Installation and Setup

<details>
<summary><b>Step-by-step instructions</b></summary>

**1. Clone the repository**

```bash
git clone https://github.com/AdityaSakhuja18/Agricultural-Commodity-Price-Analysis.git
cd Agricultural-Commodity-Price-Analysis
```

**2. Install dependencies**

```bash
pip install -r requirements.txt
```

**3. Download the data**

Download the CSV files for the districts from data.gov.in (dataset: "Variety-wise Daily Market Prices Data of Commodity") and place them in `data/raw/`.

**4. Run the ETL pipeline**

Make sure SQL Server is running. The default server is `localhost\SQLEXPRESS` with Windows login. If yours is different, change it at the top of `scripts/load_to_sqlserver.py`.

```bash
python scripts/etl_pipeline.py
```

**5. Run the SQL analysis**

Run `sql/business_analysis.sql` in SQL Server Management Studio.

**6. Explore the notebooks**

Open `notebooks/01_data_exploration.ipynb` and `notebooks/02_statistical_analysis.ipynb`.

</details>

---

## 🔮 Future Improvements

- Add more districts and years, to test the seasonal patterns over a longer period.
- Add arrivals (supply) data from another source and test its link with prices.
- Test a simple forecasting model against the "last month" baseline.
- Automate the download from data.gov.in.

---

## 👤 Author

**Aditya Sakhuja**

[![GitHub](https://img.shields.io/badge/GitHub-AdityaSakhuja18-181717?logo=github)](https://github.com/AdityaSakhuja18)

---

<div align="center">

*Data analytics, SQL, statistics and business intelligence, used to understand when and where crop prices move.*

</div>
