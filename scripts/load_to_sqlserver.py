import pandas as pd
import pyodbc
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

CLEAN_FILE = "data/cleaned/mandi_prices_clean.csv"
SERVER = r"localhost\SQLEXPRESS"
DATABASE = "mandi_bi"


def get_driver():
    drivers = [d for d in pyodbc.drivers() if "ODBC Driver" in d and "SQL Server" in d]
    if not drivers:
        raise RuntimeError("No 'ODBC Driver for SQL Server' found. Install ODBC Driver 18 from microsoft.com.")
    return sorted(drivers)[-1]


def make_engine(database):
    odbc = (
        f"DRIVER={{{get_driver()}}};SERVER={SERVER};DATABASE={database};"
        "Trusted_Connection=yes;TrustServerCertificate=yes;"
    )
    url = URL.create("mssql+pyodbc", query={"odbc_connect": odbc})
    return create_engine(url, fast_executemany=True)


def build_tables(df):
    df = df[df["in_scope"]].copy()
    df["arrival_date"] = pd.to_datetime(df["arrival_date"])

    dim_commodity = (df[["commodity"]].drop_duplicates().sort_values("commodity")
                     .reset_index(drop=True))
    dim_commodity.insert(0, "commodity_id", dim_commodity.index + 1)

    dim_market = (df[["market", "district", "state"]].drop_duplicates()
                  .sort_values(["district", "market"]).reset_index(drop=True))
    dim_market.insert(0, "market_id", dim_market.index + 1)

    dates = pd.Series(sorted(df["arrival_date"].unique()))
    dim_date = pd.DataFrame({"full_date": dates})
    dim_date["date_id"] = dim_date["full_date"].dt.strftime("%Y%m%d").astype(int)
    dim_date["year"] = dim_date["full_date"].dt.year
    dim_date["month"] = dim_date["full_date"].dt.month
    dim_date["month_name"] = dim_date["full_date"].dt.strftime("%B")
    dim_date["quarter"] = dim_date["full_date"].dt.quarter
    dim_date = dim_date[["date_id", "full_date", "year", "month", "month_name", "quarter"]]

    fact = (df.merge(dim_commodity, on="commodity")
              .merge(dim_market, on=["market", "district", "state"]))
    fact["date_id"] = fact["arrival_date"].dt.strftime("%Y%m%d").astype(int)
    fact["is_outlier"] = fact["is_outlier"].astype(int)
    fact = fact[["date_id", "market_id", "commodity_id", "variety", "grade",
                 "min_price", "max_price", "modal_price", "is_outlier"]]
    return dim_commodity, dim_market, dim_date, fact


DDL = [
    "DROP TABLE IF EXISTS fact_prices",
    "DROP TABLE IF EXISTS dim_commodity",
    "DROP TABLE IF EXISTS dim_market",
    "DROP TABLE IF EXISTS dim_date",
    """CREATE TABLE dim_commodity (
        commodity_id INT PRIMARY KEY,
        commodity VARCHAR(100) NOT NULL)""",
    """CREATE TABLE dim_market (
        market_id INT PRIMARY KEY,
        market VARCHAR(150) NOT NULL,
        district VARCHAR(100) NOT NULL,
        state VARCHAR(100) NOT NULL)""",
    """CREATE TABLE dim_date (
        date_id INT PRIMARY KEY,
        full_date DATE NOT NULL,
        [year] INT, [month] INT, month_name VARCHAR(20), quarter INT)""",
    """CREATE TABLE fact_prices (
        price_id INT IDENTITY(1,1) PRIMARY KEY,
        date_id INT NOT NULL,
        market_id INT NOT NULL,
        commodity_id INT NOT NULL,
        variety VARCHAR(100),
        grade VARCHAR(50),
        min_price DECIMAL(10,2),
        max_price DECIMAL(10,2),
        modal_price DECIMAL(10,2),
        is_outlier TINYINT,
        FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
        FOREIGN KEY (market_id) REFERENCES dim_market(market_id),
        FOREIGN KEY (commodity_id) REFERENCES dim_commodity(commodity_id))""",
    "CREATE INDEX idx_fact_date ON fact_prices(date_id)",
    "CREATE INDEX idx_fact_market ON fact_prices(market_id)",
    "CREATE INDEX idx_fact_commodity ON fact_prices(commodity_id)",
]


def main():
    master = make_engine("master").execution_options(isolation_level="AUTOCOMMIT")
    with master.connect() as conn:
        conn.execute(text(f"IF DB_ID('{DATABASE}') IS NULL CREATE DATABASE {DATABASE}"))

    engine = make_engine(DATABASE)
    dim_commodity, dim_market, dim_date, fact = build_tables(pd.read_csv(CLEAN_FILE))

    with engine.begin() as conn:
        for statement in DDL:
            conn.execute(text(statement))

    dim_commodity.to_sql("dim_commodity", engine, if_exists="append", index=False)
    dim_market.to_sql("dim_market", engine, if_exists="append", index=False)
    dim_date.to_sql("dim_date", engine, if_exists="append", index=False)
    fact.to_sql("fact_prices", engine, if_exists="append", index=False, chunksize=5000)

    with engine.connect() as conn:
        for table in ["dim_commodity", "dim_market", "dim_date", "fact_prices"]:
            n = conn.execute(text(f"SELECT COUNT(*) FROM {table}")).scalar()
            print(f"{table}: {n:,} rows")


if __name__ == "__main__":
    main()