import time
import random

class ChainingHashTable:
    def __init__(self, capacity=10):
        self.capacity = capacity
        self.buckets = [[] for _ in range(capacity)]

    def _hash(self, key):
        return sum(ord(ch) for ch in str(key)) % self.capacity

    def insert(self, key, value):
        idx = self._hash(key)
        for i, (k, _) in enumerate(self.buckets[idx]):
            if k == key:
                self.buckets[idx][i] = (key, value)
                return idx
        self.buckets[idx].append((key, value))
        return idx

    def get(self, key):
        idx = self._hash(key)
        for k, v in self.buckets[idx]:
            if k == key:
                return v
        return None

if __name__ == "__main__":
    # 1. Small table demonstrating a collision
    small_ht = ChainingHashTable(capacity=5)
    print("=== Collision Demo (capacity=5) ===")
    for sku, name in [("AB", "Mouse"), ("BA", "Keyboard"), ("CD", "Monitor")]:
        idx = small_ht.insert(sku, name)
        print(f"Inserted {sku} -> bucket {idx}")
    print("Buckets:", small_ht.buckets)
    print("Note: 'AB' and 'BA' have the same ASCII sum, so both chain into the same bucket.\n")

    # 2. Benchmark 100,000 SKUs
    n = 100_000
    skus = [f"SKU{i:06d}" for i in range(n)]
    targets = [random.choice(skus) for _ in range(1000)]

    custom_ht = ChainingHashTable(capacity=20000)
    builtin_dict = {}
    for i, s in enumerate(skus):
        custom_ht.insert(s, f"Product-{i}")
        builtin_dict[s] = f"Product-{i}"

    t0 = time.perf_counter()
    for t in targets:
        custom_ht.get(t)
    custom_ms = (time.perf_counter() - t0) * 1000

    t0 = time.perf_counter()
    for t in targets:
        builtin_dict.get(t)
    builtin_ms = (time.perf_counter() - t0) * 1000

    print("=== 1,000 Look-ups across 100,000 SKUs ===")
    print(f"Custom Chaining Hash Table : {custom_ms:.4f} ms")
    print(f"Built-in Python dict       : {builtin_ms:.4f} ms")