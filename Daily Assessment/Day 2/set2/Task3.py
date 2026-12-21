from collections import deque

def bfs_shortest_path(graph, start, goal):
    if start not in graph:
        return None
    queue = deque([[start]])
    visited = {start}

    while queue:
        path = queue.popleft()
        node = path[-1]
        if node == goal:
            return path
        for nxt in graph.get(node, []):
            if nxt not in visited:
                visited.add(nxt)
                queue.append(path + [nxt])
    return None

def has_cycle_dfs(graph):
    visited = set()
    rec_stack = set()

    def dfs(node):
        visited.add(node)
        rec_stack.add(node)
        for nxt in graph.get(node, []):
            if nxt not in visited:
                if dfs(nxt):
                    return True
            elif nxt in rec_stack:
                return True
        rec_stack.remove(node)
        return False

    for node in graph:
        if node not in visited:
            if dfs(node):
                return True
    return False

if __name__ == "__main__":
    workflow = {
        "registration": ["assessment", "surveyor"],
        "assessment": ["settlement"],
        "surveyor": ["assessment", "settlement"],
        "settlement": []
    }
    print("Shortest path (registration -> settlement):",
          bfs_shortest_path(workflow, "registration", "settlement"))
    print("Cycle in normal workflow?", has_cycle_dfs(workflow))

    # Add a loop back from assessment to registration
    loop_workflow = dict(workflow)
    loop_workflow["assessment"] = ["settlement", "registration"]
    print("Cycle in looped workflow?", has_cycle_dfs(loop_workflow))
    print("Empty graph cycle?", has_cycle_dfs({}))