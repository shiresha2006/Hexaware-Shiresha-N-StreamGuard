def linear_search_count(arr, target):
    comparisons = 0
    for i, val in enumerate(arr):
        comparisons += 1
        if val == target:
            return i, comparisons
    return -1, comparisons

def binary_search_count(arr, target):
    low, high = 0, len(arr) - 1
    comparisons = 0
    while low <= high:
        mid = (low + high) // 2
        comparisons += 1
        if arr[mid] == target:
            return mid, comparisons
        elif arr[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1, comparisons

if __name__ == "__main__":
    txns = list(range(1, 100001))
    print("Generated 100,000 sorted transaction IDs (1 to 100000).")
    target = int(input("Enter transaction ID to search: "))

    _, l_comp = linear_search_count(txns, target)
    _, b_comp = binary_search_count(txns, target)
    print(f"\nYour target -> Linear comparisons: {l_comp} | Binary comparisons: {b_comp}")

    # Best, Average (middle-ish sample), Worst
    cases = [("Best", 50000), ("Average", 25001), ("Worst", 100001)]
    print("\nBenchmark Cases:")
    for label, val in cases:
        _, lc = linear_search_count(txns, val)
        _, bc = binary_search_count(txns, val)
        print(f"{label:7} (ID={val}): Linear = {lc:6} | Binary = {bc}")