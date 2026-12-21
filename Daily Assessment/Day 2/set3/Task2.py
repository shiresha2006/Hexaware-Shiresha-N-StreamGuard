def process_scans(scans):
    last_seen = {}   # tracking_id -> set of hubs already scanned at
    double_scans = []

    for tracking_id, hub in scans:
        hubs = last_seen.setdefault(tracking_id, set())
        if hub in hubs:
            double_scans.append((tracking_id, hub))
        else:
            hubs.add(hub)
    return last_seen, double_scans

if __name__ == "__main__":
    scans = [
        ("TRK001", "MAA"), ("TRK002", "BLR"), ("TRK001", "HYD"),
        ("TRK001", "MAA"), ("TRK003", "DEL"), ("TRK002", "BLR")
    ]
    tracking_map, dupes = process_scans(scans)
    print("Double scans detected:", dupes)
    tid = input("Lookup tracking ID (e.g. TRK001): ").strip()
    print(f"Hubs visited by {tid}:", tracking_map.get(tid, "Not found"))