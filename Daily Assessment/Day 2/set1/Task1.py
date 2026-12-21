class Node:
    def __init__(self, category):
        self.category = category
        self.left = None
        self.right = None

class CategoryBST:
    def __init__(self):
        self.root = None

    def insert(self, category):
        if self.root is None:
            self.root = Node(category)
            return
        curr = self.root
        while True:
            if category.lower() < curr.category.lower():
                if curr.left is None:
                    curr.left = Node(category)
                    return
                curr = curr.left
            elif category.lower() > curr.category.lower():
                if curr.right is None:
                    curr.right = Node(category)
                    return
                curr = curr.right
            else:
                return  # ignore duplicate category

    def search(self, target):
        curr = self.root
        while curr:
            if target.lower() == curr.category.lower():
                return True
            elif target.lower() < curr.category.lower():
                curr = curr.left
            else:
                curr = curr.right
        return False

    def inorder(self, node, res):
        if node:
            self.inorder(node.left, res)
            res.append(node.category)
            self.inorder(node.right, res)

    def preorder(self, node, res):
        if node:
            res.append(node.category)
            self.preorder(node.left, res)
            self.preorder(node.right, res)

    def postorder(self, node, res):
        if node:
            self.postorder(node.left, res)
            self.postorder(node.right, res)
            res.append(node.category)

if __name__ == "__main__":
    categories = [
        "Electronics", "Apparel", "Home", "Books", "Beauty",
        "Sports", "Toys", "Grocery", "Furniture", "Automotive",
        "Jewelry", "Garden", "Pets", "Health", "Office"
    ]
    bst = CategoryBST()
    for cat in categories:
        bst.insert(cat)

    in_res, pre_res, post_res = [], [], []
    bst.inorder(bst.root, in_res)
    bst.preorder(bst.root, pre_res)
    bst.postorder(bst.root, post_res)

    print("Inorder  :", in_res)
    print("Preorder :", pre_res)
    print("Postorder:", post_res)

    query = input("\nEnter category to search (e.g. Books): ").strip()
    print(f"Found '{query}'? {bst.search(query)}")