def longest_spike_run(daily_claims, threshold=100):
    left = 0
    best_len = 0
    best_start = -1

    for right in range(len(daily_claims)):
        if daily_claims[right] <= threshold:
            left = right + 1
        else:
            curr_len = right - left + 1
            if curr_len > best_len:
                best_len = curr_len
                best_start = left

    return best_len, best_start

if __name__ == "__main__":
    print("Empty input:", longest_spike_run([]))
    days = [80, 120, 135, 110, 95, 140, 150, 160, 105, 90]
    length, start = longest_spike_run(days)
    print(f"Longest run: {length} consecutive days (starting at index {start}: {days[start:start + length]})")