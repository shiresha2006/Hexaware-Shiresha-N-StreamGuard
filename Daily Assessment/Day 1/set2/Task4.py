class ManualQueue:
    def __init__(self):
        self.data = []

    def enqueue(self, item):
        self.data.append(item)

    def dequeue(self):
        if not self.data:
            return None
        first = self.data[0]
        self.data = self.data[1:]
        return first

class AdjustmentStack:
    def __init__(self):
        self.data = []

    def push(self, item):
        self.data.append(item)

    def pop(self):
        return self.data.pop() if self.data else None

if __name__ == "__main__":
    review_q = ManualQueue()
    adj_stack = AdjustmentStack()

    while True:
        print("\n1. Flag txn for review  2. Process next review  3. Log adjustment  4. Reverse last adjustment  5. Exit")
        ch = input("Choice: ").strip()
        if ch == "1":
            review_q.enqueue(input("Transaction ID to review: "))
        elif ch == "2":
            print("Reviewing:", review_q.dequeue() or "Backlog empty")
        elif ch == "3":
            adj_stack.push(input("Adjustment note: "))
        elif ch == "4":
            print("Reversed:", adj_stack.pop() or "No adjustments left")
        elif ch == "5":
            break