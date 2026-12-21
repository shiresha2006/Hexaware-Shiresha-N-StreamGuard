class HubNode:
    def __init__(self, code):
        self.code = code
        self.left = None
        self.right = None

class HubBST:
    def __init__(self):
        self.root = None

    def insert(self, code):
        if self.root is None:
            self.root = HubNode(code)
            return
        curr = self.root
        while True:
            if code < curr.code:
                if curr.left is None:
                    curr.left = HubNode(code)
                    return
                curr = curr.left
            elif code > curr.code:
                if curr.right is None:
                    curr.right = HubNode(code)
                    return
                curr = curr.right
            else:
                return

    def search(self, code):
        curr = self.root
        while curr:
            if code == curr.code:
                return True
            curr = curr.left if code < curr.code else curr.right
        return False

    def height(self, node):
        if node is None:
            return 0
        return 1 + max(self.height(node.left), self.height(node.right))

if __name__ == "__main__":
    balanced_order = ["HYD", "BLR", "MAA", "BOM", "DEL", "CCU", "PNQ"]
    b_tree = HubBST()
    for c in balanced_order:
        b_tree.insert(c)

    sorted_order = sorted(balanced_order)
    s_tree = HubBST()
    for c in sorted_order:
        s_tree.insert(c)

    print("Mixed order height :", b_tree.height(b_tree.root))
    print("Sorted order height:", s_tree.height(s_tree.root))
    print("Search 'DEL':", b_tree.search("DEL"), "| Search 'COK':", b_tree.search("COK"))