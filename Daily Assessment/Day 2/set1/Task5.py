def find_pairs(order_values, target):
    left, right = 0, len(order_values) - 1
    pairs = []

    while left < right:
        s = order_values[left] + order_values[right]
        if s == target:
            pairs.append((order_values[left], order_values[right]))
            left += 1
            right -= 1
        elif s < target:
            left += 1
        else:
            right -= 1
    return pairs

if __name__ == "__main__":
    values = [200, 350, 500, 650, 800, 1000, 1200]
    gift_card = int(input("Enter gift-card value (e.g. 1500): "))
    print("Matching pairs:", find_pairs(values, gift_card))