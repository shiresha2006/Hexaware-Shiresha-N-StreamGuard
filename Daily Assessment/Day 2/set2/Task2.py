def normalize(text):
    return " ".join(text.strip().lower().split())

def detect_duplicate_claims(claims):
    seen = {}
    duplicates = []

    for claim in claims:
        key = (normalize(claim["policy"]), normalize(claim["date"]))
        if key in seen:
            duplicates.append((seen[key], claim["claimId"]))
        else:
            seen[key] = claim["claimId"]
    return duplicates

if __name__ == "__main__":
    sample_claims = [
        {"claimId": "CLM1", "policy": "POL-101", "date": "2026-10-14"},
        {"claimId": "CLM2", "policy": "  pol-101  ", "date": "2026-10-14"},
        {"claimId": "CLM3", "policy": "POL-202", "date": "2026-10-15"},
        {"claimId": "CLM4", "policy": "pol-101", "date": "2026-10-14"}
    ]
    print("Empty input:", detect_duplicate_claims([]))
    print("Duplicates found:", detect_duplicate_claims(sample_claims))