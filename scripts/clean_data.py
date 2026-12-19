import glob
import os
import pandas as pd

RAW_DIR = "data/raw"
OUT_DIR = "data/cleaned"

COMMODITIES = ["Wheat", "Rice", "Mustard", "Potato", "Onion", "Tomato"]

REQUIRED_COLUMNS = [
    "Arrival_Date", "Min_Price", "Max_Price", "Modal_Price",
    "Commodity", "Commodity_Code", "District", "Market",
    "State", "Variety", "Grade"
]


def clean_files(files, output_file=None, log_file=None):
    """Clean and combine the CSV files supplied to this function."""

    log = []

    def note(message):
        log.append(message)
        print(message)

    if not files:
        raise FileNotFoundError("No CSV files provided for cleaning.")

    frames = []

    for file in sorted(files):
        data = pd.read_csv(file)

        missing_columns = set(REQUIRED_COLUMNS) - set(data.columns)

        if missing_columns:
            raise ValueError(
                f"{os.path.basename(file)} is missing columns: "
                f"{missing_columns}"
            )

        note(f"Read {os.path.basename(file)}: {len(data):,} rows")
        frames.append(data)

    df = pd.concat(frames, ignore_index=True)
    note(f"Combined: {len(df):,} rows")

    text_columns = [
        "Commodity", "District", "Market",
        "Variety", "Grade", "State"
    ]

    for col in text_columns:
        df[col] = df[col].astype("string").str.strip()

    df["Arrival_Date"] = pd.to_datetime(
        df["Arrival_Date"],
        format="%d/%m/%Y",
        errors="coerce"
    )

    bad_dates = df["Arrival_Date"].isna().sum()
    df = df.dropna(subset=["Arrival_Date"]).copy()
    note(f"Invalid dates removed: {bad_dates:,}")

    before = len(df)
    df = df.drop_duplicates()
    note(f"Exact duplicates removed: {before - len(df):,}")

    df["Market"] = (
        df["Market"]
        .str.replace(r"\s*APMC$", "", regex=True, case=False)
        .str.strip()
    )

    duplicate_columns = [
        "District", "Market", "Commodity",
        "Variety", "Grade", "Arrival_Date"
    ]

    duplicate_rows = df.duplicated(
        subset=duplicate_columns,
        keep=False
    )

    duplicate_groups = df.loc[duplicate_rows]

    conflicting_groups = 0

    if not duplicate_groups.empty:
        price_counts = duplicate_groups.groupby(
            duplicate_columns,
            dropna=False
        )[["Min_Price", "Max_Price", "Modal_Price"]].nunique()

        conflicting_groups = price_counts.gt(1).any(axis=1).sum()

    note(f"Repeated business-key records found: {duplicate_rows.sum():,}")
    note(f"Groups with different reported prices: {conflicting_groups:,}")

    before = len(df)

    df = df.drop_duplicates(
        subset=duplicate_columns,
        keep="first"
    ).copy()

    note(f"Repeated business records removed: {before - len(df):,}")

    df = df.rename(columns={
        "Arrival_Date": "arrival_date",
        "Min_Price": "min_price",
        "Max_Price": "max_price",
        "Modal_Price": "modal_price",
        "Commodity": "commodity",
        "Commodity_Code": "commodity_code",
        "District": "district",
        "Market": "market",
        "State": "state",
        "Variety": "variety",
        "Grade": "grade"
    })

    price_columns = ["min_price", "max_price", "modal_price"]

    for col in price_columns:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    invalid = (
        df[price_columns].isna().any(axis=1)
        | (df["min_price"] <= 0)
        | (df["max_price"] <= 0)
        | (df["modal_price"] <= 0)
        | (df["min_price"] > df["modal_price"])
        | (df["modal_price"] > df["max_price"])
    )

    note(f"Invalid prices removed: {invalid.sum():,}")
    df = df.loc[~invalid].copy()

    median = df.groupby(
        ["commodity", "district", "market"]
    )["modal_price"].transform("median")

    df["is_outlier"] = (
        (df["modal_price"] > 3 * median)
        | (df["modal_price"] < median / 3)
    )

    note(f"Unusual prices flagged: {df['is_outlier'].sum():,}")

    df["year"] = df["arrival_date"].dt.year
    df["month"] = df["arrival_date"].dt.month
    df["year_month"] = df["arrival_date"].dt.to_period("M").astype(str)

    df["in_scope"] = df["commodity"].isin(COMMODITIES)

    note(f"Selected commodity records: {df['in_scope'].sum():,}")

    assert df["modal_price"].between(
        df["min_price"], df["max_price"]
    ).all()

    assert df["arrival_date"].notna().all()

    note(f"Final cleaned rows: {len(df):,}")

    if output_file:
        os.makedirs(os.path.dirname(output_file), exist_ok=True)
        df.to_csv(output_file, index=False)
        note(f"Saved cleaned dataset: {output_file}")

    if log_file:
        os.makedirs(os.path.dirname(log_file), exist_ok=True)

        with open(log_file, "w", encoding="utf-8") as file:
            file.write("\n".join(log))

        note(f"Saved cleaning log: {log_file}")

    return df


if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)

    files = sorted(
        file for file in glob.glob(f"{RAW_DIR}/*.csv")
        if "combined" not in os.path.basename(file).lower()
    )

    clean_files(
        files,
        output_file=os.path.join(OUT_DIR, "mandi_prices_clean.csv"),
        log_file=os.path.join(OUT_DIR, "cleaning_log.txt")
    )

    print("\nHistorical data cleaning completed successfully.")