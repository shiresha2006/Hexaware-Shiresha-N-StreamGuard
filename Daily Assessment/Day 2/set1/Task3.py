from collections import defaultdict, deque

def deployment_order_and_cycle(services, dependencies):
    # edge: prerequisite -> dependent (must deploy prerequisite first)
    graph = defaultdict(list)
    indegree = {s: 0 for s in services}

    for dependent, prereq in dependencies:
        graph[prereq].append(dependent)
        indegree[dependent] += 1

    queue = deque([s for s in services if indegree[s] == 0])
    order = []

    while queue:
        curr = queue.popleft()
        order.append(curr)
        for nxt in graph[curr]:
            indegree[nxt] -= 1
            if indegree[nxt] == 0:
                queue.append(nxt)

    has_cycle = len(order) != len(services)
    return order, has_cycle

if __name__ == "__main__":
    services = ["cart", "pricing", "inventory", "auth", "checkout"]

    # Acyclic: cart depends on pricing, pricing depends on inventory, etc.
    valid_deps = [
        ("cart", "pricing"),
        ("pricing", "inventory"),
        ("cart", "auth"),
        ("checkout", "cart")
    ]
    order, cycle = deployment_order_and_cycle(services, valid_deps)
    print("Valid dependencies -> Cycle?", cycle, "| Deploy order:", order)

    # With circular dependency: inventory -> cart -> pricing -> inventory
    cyclic_deps = valid_deps + [("inventory", "checkout")]
    order2, cycle2 = deployment_order_and_cycle(services, cyclic_deps)
    print("Cyclic dependencies -> Cycle?", cycle2, "| Partial order:", order2)