def busiest_3hr_window(rpm_data):
    window_size = 3 * 60  # 180 minutes
    if len(rpm_data) < window_size:
        return None, 0

    curr_sum = sum(rpm_data[:window_size])
    max_sum = curr_sum
    best_start = 0

    for i in range(window_size, len(rpm_data)):
        curr_sum += rpm_data[i] - rpm_data[i - window_size]
        if curr_sum > max_sum:
            max_sum = curr_sum
            best_start = i - window_size + 1

    return best_start, max_sum

if __name__ == "__main__":
    import random
    # 24 hours * 60 minutes = 1440 readings
    rpm = [random.randint(100, 400) for _ in range(1440)]
    # Inject a clear peak spike between hour 18:00 and 21:00 (minutes 1080..1260)
    for m in range(1080, 1260):
        rpm[m] = random.randint(800, 1200)

    start_min, peak_total = busiest_3hr_window(rpm)
    print(f"Busiest 3-hr window: minute {start_min} to {start_min + 179} "
          f"({start_min // 60:02d}:{start_min % 60:02d} - {(start_min + 180) // 60:02d}:{(start_min + 180) % 60:02d})")
    print(f"Total requests in window: {peak_total}")