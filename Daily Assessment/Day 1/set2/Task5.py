import csv
import time

def load_amounts(filename="transactions.csv"):
    amounts = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            amounts.append(float(row["amount"]))
    return amounts

def brute_force_min_max(arr):
    min_val = max_val = arr[0]
    comps = 0
    for val in arr[1:]:
        comps += 1
        if val < min_val:
            min_val = val
        comps += 1
        if val > max_val:
            max_val = val
    return min_val, max_val, comps

def divide_conquer_min_max(arr, low, high):
    if low == high:
        return arr[low], arr[low], 0
    if high == low + 1:
        if arr[low] < arr[high]:
            return arr[low], arr[high], 1
        return arr[high], arr[low], 1

    mid = (low + high) // 2
    min1, max1, c1 = divide_conquer_min_max(arr, low, mid)
    min2, max2, c2 = divide_conquer_min_max(arr, mid + 1, high)
    return min(min1, min2), max(max1, max2), c1 + c2 + 2

if __name__ == "__main__":
    amounts = load_amounts("transactions.csv")
    print(f"Loaded {len(amounts)} transactions.\n")

    start = time.perf_counter()
    bf_min, bf_max, bf_c = brute_force_min_max(amounts)
    bf_time = (time.perf_counter() - start) * 1000

    start = time.perf_counter()
    dc_min, dc_max, dc_c = divide_conquer_min_max(amounts, 0, len(amounts) - 1)
    dc_time = (time.perf_counter() - start) * 1000

    print("=== Brute Force Scan ===")
    print(f"Lowest Amount  : {bf_min:.2f}")
    print(f"Highest Amount : {bf_max:.2f}")
    print(f"Comparisons    : {bf_c}")
    print(f"Time Taken     : {bf_time:.2f} ms\n")

    print("=== Divide and Conquer ===")
    print(f"Lowest Amount  : {dc_min:.2f}")
    print(f"Highest Amount : {dc_max:.2f}")
    print(f"Comparisons    : {dc_c}")
    print(f"Time Taken     : {dc_time:.2f} ms")