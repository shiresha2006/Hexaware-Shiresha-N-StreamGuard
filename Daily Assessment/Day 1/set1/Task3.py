import csv

def detect_duplicates(filename="orders.csv"):
    seen = {}
    duplicates = []

    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            minute_bucket = row["createdAt"][:16]  # 'YYYY-MM-DD HH:MM'
            key = (row["customerId"], float(row["amount"]), minute_bucket)

            if key in seen:
                duplicates.append((seen[key], row["orderId"], key))
            else:
                seen[key] = row["orderId"]

    return duplicates

if __name__ == "__main__":
    file_name = input("Enter CSV filename (default orders.csv): ").strip() or "orders.csv"
    dups = detect_duplicates(file_name)
    print(f"\nTotal duplicate orders flagged: {len(dups)}")
    for orig, dup, key in dups[:10]:
        print(f"Original: {orig} | Duplicate: {dup} | Match (Cust, Amt, Min): {key}")