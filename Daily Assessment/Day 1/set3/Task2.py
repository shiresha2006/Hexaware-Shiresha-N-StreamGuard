import csv
import time

def load_appointments(filename="patients.csv"):
    appts = []
    with open(filename, mode="r") as f:
        reader = csv.DictReader(f)
        for row in reader:
            appts.append({
                "patientId": row["patientId"],
                "name": row["name"],
                "urgency": int(row["urgency"]),
                "arrivalTime": row["arrivalTime"],
                "slot": row["slot"]
            })
    return appts

def selection_sort(appts):
    arr = appts[:]
    swaps = 0
    n = len(arr)
    for i in range(n):
        min_idx = i
        for j in range(i + 1, n):
            if (arr[j]["urgency"], arr[j]["arrivalTime"]) < (arr[min_idx]["urgency"], arr[min_idx]["arrivalTime"]):
                min_idx = j
        if min_idx != i:
            arr[i], arr[min_idx] = arr[min_idx], arr[i]
            swaps += 1
    return arr, swaps

def quick_sort(appts):
    swaps = [0]

    def _partition(arr, low, high):
        pivot = (arr[high]["urgency"], arr[high]["arrivalTime"])
        i = low - 1
        for j in range(low, high):
            if (arr[j]["urgency"], arr[j]["arrivalTime"]) <= pivot:
                i += 1
                if i != j:
                    arr[i], arr[j] = arr[j], arr[i]
                    swaps[0] += 1
        if i + 1 != high:
            arr[i + 1], arr[high] = arr[high], arr[i + 1]
            swaps[0] += 1
        return i + 1

    def _qs(arr, low, high):
        if low < high:
            p = _partition(arr, low, high)
            _qs(arr, low, p - 1)
            _qs(arr, p + 1, high)

    data = appts[:]
    _qs(data, 0, len(data) - 1)
    return data, swaps[0]

if __name__ == "__main__":
    appts = load_appointments("patients.csv")

    start = time.perf_counter()
    s_sorted, s_swaps = selection_sort(appts)
    s_time = (time.perf_counter() - start) * 1000

    start = time.perf_counter()
    q_sorted, q_swaps = quick_sort(appts)
    q_time = (time.perf_counter() - start) * 1000

    print("\nFirst 5 sorted appointments:")
    for a in q_sorted[:5]:
        print(f"  {a['patientId']} | Urgency: {a['urgency']} | Arrival: {a['arrivalTime']} | Slot: {a['slot']}")

    print("\nLast 5 sorted appointments:")
    for a in q_sorted[-5:]:
        print(f"  {a['patientId']} | Urgency: {a['urgency']} | Arrival: {a['arrivalTime']} | Slot: {a['slot']}")

    # Unindented so these print once after the loop
    print(f"\nRecords sorted : {len(appts)}")
    print(f"Selection Sort -> Swaps: {s_swaps:6} | Time: {s_time:.2f} ms")
    print(f"Quick Sort     -> Swaps: {q_swaps:6} | Time: {q_time:.2f} ms")
    
