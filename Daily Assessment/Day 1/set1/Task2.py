import csv
import time

def load_first_n_orders(filename="orders.csv", n=10000):
    orders = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for i, row in enumerate(reader):
            if i >= n:
                break
            orders.append({"orderId": int(row["orderId"]), "amount": float(row["amount"])})
    return orders

def bubble_sort_desc(arr):
    data = arr[:]
    n = len(data)
    for i in range(n):
        swapped = False
        for j in range(0, n - i - 1):
            if data[j]["amount"] < data[j + 1]["amount"]:
                data[j], data[j + 1] = data[j + 1], data[j]
                swapped = True
        if not swapped:
            break
    return data

def merge_sort_desc(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr) // 2
    left = merge_sort_desc(arr[:mid])
    right = merge_sort_desc(arr[mid:])
    return merge_desc(left, right)

def merge_desc(left, right):
    result = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["amount"] >= right[j]["amount"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result

if __name__ == "__main__":
    n = int(input("Enter number of records to benchmark (default 10000): ") or 10000)
    orders = load_first_n_orders("orders.csv", n)

    start = time.perf_counter()
    res_bubble = bubble_sort_desc(orders)
    t_bubble = time.perf_counter() - start

    start = time.perf_counter()
    res_merge = merge_sort_desc(orders)
    t_merge = time.perf_counter() - start

    start = time.perf_counter()
    res_builtin = sorted(orders, key=lambda x: x["amount"], reverse=True)
    t_builtin = time.perf_counter() - start

    print(f"\nTop 3 highest orders: {res_builtin[:3]}")
    print(f"Bubble Sort time   : {t_bubble:.4f} s")
    print(f"Merge Sort time    : {t_merge:.4f} s")
    print(f"Built-in Sort time : {t_builtin:.4f} s")