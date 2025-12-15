import sys
from functools import reduce

# def col_nums(arr):
#     nums = []
#     for n in arr:
def sum_op(col_nums):
    res_sum = 0

    for line in col_nums:
        op = line[-1]
        nums = [int(n.strip()) for n in line[:-1]]

        if op == '*':
            res = reduce(lambda r, n: r * n, nums, 1)
        elif op == '+':
            res = reduce(lambda r, n: r + n, nums, 0)

        # print(line, op, nums, res)

        res_sum += res

    return res_sum


lines = [line for line in sys.stdin]


# Part 1

split_lines = [line.strip().split() for line in lines]
# transverse = [[row[i] for row in split_lines] for i in range(len(split_lines[0]))]
transverse = [*zip(*split_lines)]

print('Part 1:', sum_op(transverse))


# Part 2

ops = lines[-1].split()
# cols = [''.join(line[i] for line in lines[:-1]) for i in range(max([len(l.rstrip()) for l in lines[:-1]]))]
cols = [''.join(l) for l in zip(*lines[:-1])][:-1]

eqns = []

col_idx = 0
for op in ops:
    eqn = []

    while col_idx < len(cols) and cols[col_idx].strip() != '':
        eqn.append(cols[col_idx])
        col_idx += 1

    col_idx += 1

    eqn.append(op)

    eqns.append(eqn)

print('Part 2:', sum_op(eqns))

