import glob
import hashlib
import json
import os
import sys
import time

from clean_data import clean_files, RAW_DIR, OUT_DIR
import load_to_sqlserver

STATE_FILE = "data/.last_run.json"


def raw_files():
    return sorted(
        f for f in glob.glob(f"{RAW_DIR}/*.csv")
        if "combined" not in os.path.basename(f).lower()
    )


def fingerprint(files):
    h = hashlib.md5()
    for f in files:
        h.update(os.path.basename(f).encode())
        with open(f, "rb") as fh:
            for chunk in iter(lambda: fh.read(1 << 20), b""):
                h.update(chunk)
    return h.hexdigest()


def main():
    files = raw_files()
    if not files:
        sys.exit("No CSV files found in data/raw.")

    current = fingerprint(files)
    last = None
    if os.path.exists(STATE_FILE):
        with open(STATE_FILE) as fh:
            last = json.load(fh).get("fingerprint")

    if current == last and "--force" not in sys.argv:
        print("No new or changed files in data/raw. Nothing to do. (Use --force to run anyway.)")
        return

    start = time.time()

    print("\n--- Extract and transform ---")
    clean_files(
        files,
        output_file=os.path.join(OUT_DIR, "mandi_prices_clean.csv"),
        log_file=os.path.join(OUT_DIR, "cleaning_log.txt"),
    )

    print("\n--- Load into SQL Server ---")
    load_to_sqlserver.main()

    with open(STATE_FILE, "w") as fh:
        json.dump({"fingerprint": current, "ran_at": time.strftime("%Y-%m-%d %H:%M:%S")}, fh)

    print(f"\nPipeline finished in {time.time() - start:.0f} seconds")


if __name__ == "__main__":
    main()