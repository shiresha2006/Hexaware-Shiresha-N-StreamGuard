def insertion_sort_by_date(txns):
    arr = txns[:]
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j]["date"] > key["date"]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key
    return arr

def merge_sort_by_date(txns):
    if len(txns) <= 1:
        return txns
    mid = len(txns) // 2
    left = merge_sort_by_date(txns[:mid])
    right = merge_sort_by_date(txns[mid:])
    res = []
    i = j = 0
    while i < len(left) and j < len(right):
        if left[i]["date"] <= right[j]["date"]:  # '<=' preserves stability
            res.append(left[i])
            i += 1
        else:
            res.append(right[j])
            j += 1
    res.extend(left[i:])
    res.extend(right[j:])
    return res

if __name__ == "__main__":
    n = int(input("How many transactions to enter? (e.g. 4): "))
    txns = []
    for _ in range(n):
        tid = input("  Transaction ID: ")
        date = input("  Date/Time (YYYY-MM-DD HH:MM): ")
        amt = float(input("  Amount: "))
        txns.append({"id": tid, "date": date, "amount": amt})

    print("\nInsertion Sort Output:")
    for t in insertion_sort_by_date(txns):
        print(" ", t)

    print("\nMerge Sort Output:")
    for t in merge_sort_by_date(txns):
        print(" ", t)