import sys
import heapq
import itertools
from functools import reduce
from collections import Counter


def dist(pos1, pos2):
    return sum((a - b) ** 2 for a, b in zip(pos1, pos2)) ** 0.5

def root(tree, node):
    if tree[node] is None:
        return node

    return root(tree, tree[node])

boxes = [tuple(map(int, line.split(','))) for line in sys.stdin]

# print(boxes)

dists = [(dist(a, b), a, b) for a, b in itertools.combinations(boxes, 2)]

heapq.heapify(dists)

tree = {box: None for box in boxes}
node_counts = Counter({box: 1 for box in boxes})

conns = 0
while dists:
    d, a, b = heapq.heappop(dists)

    # print(a, b)

    a_root = root(tree, a) 
    b_root = root(tree, b)

    if a_root != b_root:
        tree[b_root] = a_root

        node_counts[a_root] += node_counts[b_root]
        del node_counts[b_root]

        if len(node_counts) == 1:
            print('Part 2')
            print(a, b, a[0] * b[0])
            break

    conns += 1
    if conns == 1000:
        print('Part 1')
        print(sum(1 for node in tree if tree[node] is None))
        print(reduce(lambda a, b: a*b[1], node_counts.most_common(3), 1))
        print()


    # print(tree)

