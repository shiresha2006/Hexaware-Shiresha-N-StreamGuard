def merge_sorted_claims(list_a, list_b):
    i = j = 0
    merged = []
    while i < len(list_a) and j < len(list_b):
        if list_a[i] <= list_b[j]:
            merged.append(list_a[i])
            i += 1
        else:
            merged.append(list_b[j])
            j += 1
    merged.extend(list_a[i:])
    merged.extend(list_b[j:])
    return merged

if __name__ == "__main__":
    print("Empty test:", merge_sorted_claims([], [101, 102]))
    north = [101, 105, 110, 110]
    south = [102, 105, 112, 120]
    print("Merged (with duplicates):", merge_sorted_claims(north, south))