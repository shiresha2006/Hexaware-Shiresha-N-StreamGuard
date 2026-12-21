import csv
import time

def load_orders(filename="orders.csv"):
    orders = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            row["orderId"] = int(row["orderId"])
            row["amount"] = float(row["amount"])
            orders.append(row)
    return orders

def linear_search(orders, target_id):
    for idx, order in enumerate(orders):
        if order["orderId"] == target_id:
            return idx, order
    return -1, None

def binary_search(sorted_orders, target_id):
    low, high = 0, len(sorted_orders) - 1
    while low <= high:
        mid = (low + high) // 2
        if sorted_orders[mid]["orderId"] == target_id:
            return mid, sorted_orders[mid]
        elif sorted_orders[mid]["orderId"] < target_id:
            low = mid + 1
        else:
            high = mid - 1
    return -1, None

if __name__ == "__main__":
    orders = load_orders()
    sorted_orders = sorted(orders, key=lambda x: x["orderId"])
    print(f"Loaded {len(orders)} orders. (IDs roughly start at 100001)")

    target = int(input("Enter orderId to search: "))

    start = time.perf_counter()
    l_idx, l_res = linear_search(orders, target)
    l_time = (time.perf_counter() - start) * 1000

    start = time.perf_counter()
    b_idx, b_res = binary_search(sorted_orders, target)
    b_time = (time.perf_counter() - start) * 1000

    if l_res:
        print(f"\nFound: {l_res}")
    else:
        print("\nOrder ID not found.")

    print(f"Linear Search Time : {l_time:.5f} ms")
    print(f"Binary Search Time : {b_time:.5f} ms")