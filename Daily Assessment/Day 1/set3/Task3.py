import csv
import time

def load_bookings(filename="patients.csv"):
    bookings = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            bookings.append({
                "patientId": row["patientId"],
                "name": row["name"],
                "slot": row["slot"]
            })
    return bookings

def detect_conflicts_hash(bookings):
    booked = set()
    conflicts = []
    for b in bookings:
        key = (b["patientId"], b["slot"])
        if key in booked:
            conflicts.append(b)
        else:
            booked.add(key)
    return conflicts

if __name__ == "__main__":
    bookings = load_bookings("patients.csv")

    start = time.perf_counter()
    conflicts = detect_conflicts_hash(bookings)
    elapsed = (time.perf_counter() - start) * 1000

    print(f"Scanned {len(bookings)} bookings in {elapsed:.2f} ms.")
    print(f"Double-booked slots found: {len(conflicts)}")
    for c in conflicts:
        print(f"  Conflict -> {c['patientId']} ({c['name']}) | Slot: {c['slot']}")