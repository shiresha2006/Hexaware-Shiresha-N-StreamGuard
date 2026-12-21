from collections import deque

# Adjacency list (undirected direct routes between 10 hubs)
network = {
    "DEL": ["JAI", "LKO"],
    "JAI": ["DEL", "AMD"],
    "LKO": ["DEL", "CCU"],
    "IXC": ["DEL"],
    "AMD": ["JAI", "BOM"],
    "BOM": ["AMD", "PNQ", "HYD"],
    "PNQ": ["BOM", "BLR"],
    "HYD": ["BOM", "BLR", "MAA", "CCU"],
    "CCU": ["LKO", "HYD"],
    "BLR": ["PNQ", "HYD", "MAA"],
    "MAA": ["HYD", "BLR"]
}

def fewest_hops_bfs(graph, start, goal):
    queue = deque([[start]])
    visited = {start}
    while queue:
        path = queue.popleft()
        curr = path[-1]
        if curr == goal:
            return path
        for nxt in graph.get(curr, []):
            if nxt not in visited:
                visited.add(nxt)
                queue.append(path + [nxt])
    return None

def reachable_dfs(graph, start):
    visited = set()
    order = []
    def dfs(u):
        visited.add(u)
        order.append(u)
        for v in graph.get(u, []):
            if v not in visited:
                dfs(v)
    dfs(start)
    return order

if __name__ == "__main__":
    print("Fewest hops DEL -> MAA:", fewest_hops_bfs(network, "DEL", "MAA"))
    print("All hubs reachable from DEL:", reachable_dfs(network, "DEL"))