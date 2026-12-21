from collections import deque

class CustomStack:
    def __init__(self):
        self.items = []

    def push(self, item):
        self.items.append(item)

    def pop(self):
        return self.items.pop() if self.items else None

class CustomQueue:
    def __init__(self):
        self.items = []

    def enqueue(self, item):
        self.items.append(item)

    def dequeue(self):
        return self.items.pop(0) if self.items else None

if __name__ == "__main__":
    undo_stack = CustomStack()
    dispatch_queue = CustomQueue()
    builtin_queue = deque()

    while True:
        print("\n1. Edit Order (Push Undo)  2. Undo Last Edit  3. Add to Dispatch  4. Dispatch Next  5. Exit")
        choice = input("Choose an option: ").strip()

        if choice == "1":
            edit = input("Enter order edit note: ")
            undo_stack.push(edit)
            print("Saved edit to undo history.")
        elif choice == "2":
            undone = undo_stack.pop()
            print(f"Undid edit: {undone}" if undone else "Nothing to undo.")
        elif choice == "3":
            oid = input("Enter orderId for dispatch: ")
            dispatch_queue.enqueue(oid)
            builtin_queue.append(oid)
            print(f"Order {oid} added to dispatch line.")
        elif choice == "4":
            custom_out = dispatch_queue.dequeue()
            builtin_out = builtin_queue.popleft() if builtin_queue else None
            print(f"Dispatched (Custom): {custom_out} | (deque): {builtin_out}")
        elif choice == "5":
            break