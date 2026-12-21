import csv
import random
from datetime import datetime, timedelta

def generate_transactions_csv(filename="transactions.csv", count=100000):
    base_time = datetime(2026, 10, 14, 8, 0, 0)
    merchants = ["Amazon", "Swiggy", "Uber", "Flipkart", "BigBasket", "Zomato", "Shell"]

    with open(filename, mode="w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["transactionId", "accountId", "amount", "merchant", "timestamp"])

        for i in range(1, count + 1):
            acc = f"ACC{random.randint(1000, 5000)}"
            amount = round(random.uniform(50.0, 15000.0), 2)
            merchant = random.choice(merchants)
            ts = base_time + timedelta(seconds=random.randint(0, 86400))
            writer.writerow([i, acc, amount, merchant, ts.strftime("%Y-%m-%d %H:%M:%S")])

            # Inject a duplicate posting within 60 seconds every 20,000 rows
            if i % 20000 == 0:
                dup_ts = ts + timedelta(seconds=random.randint(5, 45))
                writer.writerow([count + i, acc, amount, merchant, dup_ts.strftime("%Y-%m-%d %H:%M:%S")])

    print(f"Created {filename} successfully.")

if __name__ == "__main__":
    generate_transactions_csv()