def greedy_coins(amount, denoms):
    sorted_denoms = sorted(denoms, reverse=True)
    result = []
    remaining = amount
    for coin in sorted_denoms:
        while remaining >= coin:
            remaining -= coin
            result.append(coin)
    return result if remaining == 0 else None

def dp_coins(amount, denoms):
    dp = [float("inf")] * (amount + 1)
    dp[0] = 0
    choice = [-1] * (amount + 1)

    for a in range(1, amount + 1):
        for coin in denoms:
            if coin <= a and dp[a - coin] + 1 < dp[a]:
                dp[a] = dp[a - coin] + 1
                choice[a] = coin

    if dp[amount] == float("inf"):
        return None

    result = []
    curr = amount
    while curr > 0:
        result.append(choice[curr])
        curr -= choice[curr]
    return result

if __name__ == "__main__":
    amount = int(input("Enter refund amount: "))
    denom_input = input("Enter denominations separated by space (e.g. 1 3 4): ").strip()
    denoms = [int(x) for x in denom_input.split()] if denom_input else [1, 3, 4]

    g_res = greedy_coins(amount, denoms)
    dp_res = dp_coins(amount, denoms)

    print(f"\nGreedy result ({len(g_res) if g_res else 'N/A'} coins): {g_res}")
    print(f"DP result     ({len(dp_res) if dp_res else 'N/A'} coins): {dp_res}")