import csv
from datetime import datetime

def find_duplicate_postings_csv(filename="transactions.csv"):
    last_seen = {}
    flagged = []

    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            key = (row["accountId"], float(row["amount"]), row["merchant"])
            ts = datetime.strptime(row["timestamp"], "%Y-%m-%d %H:%M:%S")

            if key in last_seen:
                diff = (ts - last_seen[key]).total_seconds()
                if 0 <= diff <= 60:
                    flagged.append((row, diff))
            last_seen[key] = ts

    return flagged

if __name__ == "__main__":
    dups = find_duplicate_postings_csv("transactions.csv")
    print(f"Flagged {len(dups)} duplicate posting(s):")
    for row, gap in dups:
        print(f"  {row['transactionId']} | {row['accountId']} | {row['amount']} | {row['merchant']} (gap: {gap:.0f}s)")