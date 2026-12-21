class TokenQueue:
    def __init__(self):
        self.items = []

    def enqueue(self, token):
        self.items.append(token)

    def dequeue(self):
        if not self.items:
            return None
        first = self.items[0]
        self.items = self.items[1:]
        return first

    def show_line(self):
        return self.items[:]

class HistoryStack:
    def __init__(self):
        self.items = []

    def push(self, patient_id):
        self.items.append(patient_id)

    def pop(self):
        return self.items.pop() if self.items else None

    def show_history(self):
        return self.items[::-1]  # most recent first

if __name__ == "__main__":
    walkin_q = TokenQueue()
    recent_stack = HistoryStack()

    while True:
        print("\n1. Issue Walk-in Token  2. Call Next Token  3. Open Patient Record")
        print("4. Go Back (Last Viewed)  5. View Queue & History  6. Exit")
        ch = input("Choice: ").strip()

        if ch == "1":
            tok = input("Enter token / patient name: ")
            walkin_q.enqueue(tok)
            print(f"Added {tok} to walk-in queue.")
        elif ch == "2":
            nxt = walkin_q.dequeue()
            print(f"Calling: {nxt}" if nxt else "No patients waiting.")
        elif ch == "3":
            pid = input("Enter patientId opened: ")
            recent_stack.push(pid)
            print(f"Logged {pid} in history.")
        elif ch == "4":
            prev = recent_stack.pop()
            print(f"Returning to: {prev}" if prev else "History is empty.")
        elif ch == "5":
            print("Waiting Line (FIFO):", walkin_q.show_line())
            print("Recent Views (LIFO):", recent_stack.show_history())
        elif ch == "6":
            break