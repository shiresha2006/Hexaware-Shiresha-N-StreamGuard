import csv
import random
from datetime import datetime, timedelta

def generate_orders_csv(filename="orders.csv", count=50000):
    base_time = datetime(2026, 10, 14, 9, 0, 0)
    with open(filename, mode="w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["orderId", "customerId", "amount", "createdAt"])

        for i in range(1, count + 1):
            order_id = 100000 + i
            cust_id = f"C{random.randint(1000, 9999)}"
            amount = round(random.uniform(100.0, 25000.0), 2)
            timestamp = base_time + timedelta(seconds=random.randint(0, 86400))
            writer.writerow([order_id, cust_id, amount, timestamp.strftime("%Y-%m-%d %H:%M:%S")])

            # Inject a few intentional duplicates for Task 3 testing
            if i % 10000 == 0:
                dup_time = timestamp + timedelta(seconds=random.randint(1, 20))
                writer.writerow([order_id + 500000, cust_id, amount, dup_time.strftime("%Y-%m-%d %H:%M:%S")])

    print(f"Created {filename} successfully.")

if __name__ == "__main__":
    generate_orders_csv()