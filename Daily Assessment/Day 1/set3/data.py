import csv
import random
from datetime import datetime, timedelta

def generate_patients_csv(filename="patients.csv", count=20000):
    base_time = datetime(2026, 10, 14, 8, 0, 0)
    first_names = ["Aarav", "Priya", "Karthik", "Divya", "Rohan", "Ananya", "Vikram", "Sneha", "Meera", "Arjun"]
    last_names = ["Sharma", "Nair", "Reddy", "Iyer", "Patel", "Kumar", "Rao", "Verma", "Menon", "Gupta"]
    slots = ["09:00", "09:30", "10:00", "10:30", "11:00", "11:30", "12:00", "14:00", "14:30", "15:00", "15:30", "16:00"]

    with open(filename, mode="w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["patientId", "name", "urgency", "arrivalTime", "slot"])

        for i in range(1, count + 1):
            pid = f"P{10000 + i}"
            name = f"{random.choice(first_names)} {random.choice(last_names)}"
            urgency = random.choice([1, 2, 3])  # 1=Critical, 2=High, 3=Normal
            arrival = (base_time + timedelta(minutes=random.randint(0, 480))).strftime("%H:%M")
            slot = random.choice(slots)

            writer.writerow([pid, name, urgency, arrival, slot])

            # Inject a few intentional double-bookings for Task 3 testing
            if i % 4000 == 0:
                writer.writerow([pid, name, urgency, arrival, slot])

    print(f"Created {filename} successfully.")

if __name__ == "__main__":
    generate_patients_csv()