def highest_avg_4hr_window(hourly_counts, k=4):
    if len(hourly_counts) < k:
        return -1, 0.0
    curr_sum = sum(hourly_counts[:k])
    best_sum = curr_sum
    best_start = 0

    for i in range(k, len(hourly_counts)):
        curr_sum += hourly_counts[i] - hourly_counts[i - k]
        if curr_sum > best_sum:
            best_sum = curr_sum
            best_start = i - k + 1

    return best_start, best_sum / k

if __name__ == "__main__":
    counts = [120, 150, 200, 180, 300, 420, 510, 480, 390, 210, 160, 140]
    start, avg = highest_avg_4hr_window(counts)
    print(f"Best 4-hour window: hours {start}..{start + 3} -> {counts[start:start + 4]} | Avg: {avg:.2f}")