import csv
import random
import time

def load_patients(filename="patients.csv"):
    patients = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            patients.append(row)
    return patients

def linear_search(records, target_id):
    for i, rec in enumerate(records):
        if rec["patientId"] == target_id:
            return i, rec
    return -1, None

def binary_search(sorted_records, target_id):
    low, high = 0, len(sorted_records) - 1
    while low <= high:
        mid = (low + high) // 2
        if sorted_records[mid]["patientId"] == target_id:
            return mid, sorted_records[mid]
        elif sorted_records[mid]["patientId"] < target_id:
            low = mid + 1
        else:
            high = mid - 1
    return -1, None

if __name__ == "__main__":
    patients = load_patients("patients.csv")
    sorted_patients = sorted(patients, key=lambda x: x["patientId"])

    all_ids = [p["patientId"] for p in patients]
    lookups = 1000
    targets = [random.choice(all_ids) for _ in range(lookups)]

    start = time.perf_counter()
    for tid in targets:
        linear_search(patients, tid)
    t_lin = (time.perf_counter() - start) * 1000

    start = time.perf_counter()
    for tid in targets:
        binary_search(sorted_patients, tid)
    t_bin = (time.perf_counter() - start) * 1000

    print(f"Records loaded : {len(patients)}")
    print(f"Time for {lookups} look-ups:")
    print(f"  Linear Search : {t_lin:.2f} ms")
    print(f"  Binary Search : {t_bin:.2f} ms")