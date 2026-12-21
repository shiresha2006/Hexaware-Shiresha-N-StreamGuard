import time
def greedy_max_appointments(slots):
    sorted_slots = sorted(slots, key=lambda x: x[1])
    chosen = []
    last_end = -1
    for start, end in sorted_slots:
        if start >= last_end:
            chosen.append((start, end))
            last_end = end
    return chosen

def dp_max_appointments(slots):
    sorted_slots = sorted(slots, key=lambda x: x[1])
    n = len(sorted_slots)
    if n == 0:
        return []

    dp = [1] * n
    prev = [-1] * n

    for i in range(n):
        for j in range(i):
            if sorted_slots[j][1] <= sorted_slots[i][0] and dp[j] + 1 > dp[i]:
                dp[i] = dp[j] + 1
                prev[i] = j

    best_idx = max(range(n), key=lambda i: dp[i])
    chosen = []
    while best_idx != -1:
        chosen.append(sorted_slots[best_idx])
        best_idx = prev[best_idx]
    return chosen[::-1]

if __name__ == "__main__":
    n = int(input("Enter number of appointment slots: "))
    slots = []
    for i in range(n):
        s = int(input(f"Slot {i + 1} start (24-hr, e.g. 900): "))
        e = int(input(f"Slot {i + 1} end   (24-hr, e.g. 1030): "))
        slots.append((s, e))

    start = time.perf_counter()
    g_res = greedy_max_appointments(slots)
    g_time = (time.perf_counter() - start) * 1000

    start = time.perf_counter()
    d_res = dp_max_appointments(slots)
    d_time = (time.perf_counter() - start) * 1000

    print("\n=== Comparison ===")
    print(f"Greedy -> {len(g_res)} appts: {g_res} | Time: {g_time:.4f} ms | Time Complexity: O(n log n) | Space: O(n)")
    print(f"DP     -> {len(d_res)} appts: {d_res} | Time: {d_time:.4f} ms | Time Complexity: O(n^2)     | Space: O(n)")