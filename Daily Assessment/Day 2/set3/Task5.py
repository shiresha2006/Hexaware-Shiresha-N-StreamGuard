import re

def is_route_palindrome(route):
    # Extract alphanumeric hub codes (ignores spaces, arrows, hyphens, etc.) and lowercase them
    hubs = re.findall(r"[A-Za-z0-9]+", route.lower())
    left, right = 0, len(hubs) - 1

    while left < right:
        if hubs[left] != hubs[right]:
            return False
        left += 1
        right -= 1
    return True

if __name__ == "__main__":
    samples = [
        "DEL -> BOM -> HYD -> BOM -> DEL",
        "maa - blr - DEL - blr - MAA",
        "DEL -> JAI -> AMD -> BOM"
    ]
    for s in samples:
        print(f"'{s}' -> Palindrome? {is_route_palindrome(s)}")