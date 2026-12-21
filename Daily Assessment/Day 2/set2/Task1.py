class ClaimNode:
    def __init__(self, claim_id):
        self.claim_id = claim_id
        self.left = None
        self.right = None

class ClaimBST:
    def __init__(self):
        self.root = None

    def insert(self, cid):
        if self.root is None:
            self.root = ClaimNode(cid)
            return
        curr = self.root
        while True:
            if cid < curr.claim_id:
                if curr.left is None:
                    curr.left = ClaimNode(cid)
                    return
                curr = curr.left
            elif cid > curr.claim_id:
                if curr.right is None:
                    curr.right = ClaimNode(cid)
                    return
                curr = curr.right
            else:
                return  # duplicate ignored

    def search(self, cid):
        curr = self.root
        while curr:
            if cid == curr.claim_id:
                return True
            curr = curr.left if cid < curr.claim_id else curr.right
        return False

    def inorder(self, node, out):
        if node:
            self.inorder(node.left, out)
            out.append(node.claim_id)
            self.inorder(node.right, out)

    def preorder(self, node, out):
        if node:
            out.append(node.claim_id)
            self.preorder(node.left, out)
            self.preorder(node.right, out)

    def postorder(self, node, out):
        if node:
            self.postorder(node.left, out)
            self.postorder(node.right, out)
            out.append(node.claim_id)

if __name__ == "__main__":
    bst = ClaimBST()
    for cid in [500, 300, 700, 200, 400, 600, 800, 300]:  # includes duplicate 300
        bst.insert(cid)

    i_out, pr_out, po_out = [], [], []
    bst.inorder(bst.root, i_out)
    bst.preorder(bst.root, pr_out)
    bst.postorder(bst.root, po_out)

    print("Inorder  (sorted):", i_out)
    print("Preorder         :", pr_out)
    print("Postorder        :", po_out)
    print("Search 400:", bst.search(400), "| Search 999:", bst.search(999))
    print("Empty BST check  :", ClaimBST().search(100))