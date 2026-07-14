from collections import defaultdict
import math
import itertools
import sys
from functools import cache
import numpy as np
import scipy as sp
import pulp as pl


def parse_schem(line):
    strs = line.split()

    lights = set(i for i, s in enumerate(strs[0][1:-1]) if s == '#')
    buttons = tuple(frozenset(int(n) for n in s[1:-1].split(',')) for s in strs[1:-1])
    joltage = tuple(int(n) for n in strs[-1][1:-1].split(','))

    return lights, buttons, joltage


def min_buttons_to_target(target: set, buttons: tuple[frozenset]):
    curr = set()
    curr_btns = []

    def min_btns(i):
        nonlocal curr

        if curr == target:
            print(target, curr_btns)

            return curr_btns[:]

        if i == len(buttons):
            return None

        excl = min_btns(i + 1)

        curr = (curr | buttons[i]) - (curr & buttons[i])
        curr_btns.append(buttons[i])
        
        incl = min_btns(i + 1)    

        curr = (curr | buttons[i]) - (curr & buttons[i])
        curr_btns.pop()

        if incl is None:
            return excl
        elif excl is None:
            return incl
        else:
            return min([incl, excl], key=len)

    return min_btns(0)


def min_buttons_to_target_2(target: set, buttons: tuple[frozenset]):
    @cache
    def min_btns(trgt, i):
        if trgt == set():
            return 0, []

        if i == len(buttons):
            return None, []

        excl, excl_btns = min_btns(trgt, i + 1)
        incl, incl_btns = min_btns((trgt | buttons[i]) - (trgt & buttons[i]), i + 1)

        if incl is not None and (excl is None or incl + 1 < excl):
            return 1 + incl, [buttons[i]] + incl_btns
        else:
            return excl, excl_btns

    return min_btns(frozenset(target), 0)


def cache2(foo):
    c = dict()

    hit_count = 0
    call_count = 0

    def cached_foo(*args):
        nonlocal hit_count, call_count

        t = tuple(args)

        call_count += 1

        if t in c:
            hit_count += 1
            print('hit', t, c[t])
            print('hit rate:', hit_count / call_count)

            return c[t]

        ret = foo(*args)

        c[t] = ret

        return ret

    return cached_foo



def min_buttons_to_joltage(target: tuple[int], buttons: tuple[frozenset]):
    # @cache
    def min_btns(trgt, i):
        # print(trgt, i)

        if all(n == 0 for n in trgt):
            return 0, []

        if i == len(buttons) or any(n < 0 for n in trgt):
            return None, []

        incl, incl_btns = min_btns(tuple(n if j not in buttons[i] else n - 1 for j, n in enumerate(trgt)), i)
        excl, excl_btns = min_btns(trgt, i + 1)

        if incl is not None and (excl is None or incl + 1 < excl):
            return 1 + incl, [buttons[i]] + incl_btns
        else:
            return excl, excl_btns

    return min_btns(target, 0)


def min_buttons_to_joltage_2(target: tuple[int], buttons: tuple[frozenset]):
    @cache2
    def min_btns(trgt):
        # print(trgt)

        if all(n == 0 for n in trgt):
            return 0, []

        if any(n < 0 for n in trgt):
            return None, []

        min_btn_count = None
        min_btn_seq = []

        for btn in buttons:
            max_presses = min(n for i, n in enumerate(trgt) if i in btn)

            # print(trgt, btn, max_presses)

            if max_presses > 0 and (min_btn_count is None or max_presses < min_btn_count):
                new_trgt = tuple(n - max_presses if i in btn else n for i, n in enumerate(trgt))

                btn_count, btn_seq = min_btns(new_trgt)

                if btn_count is not None and (min_btn_count is None or btn_count + max_presses < min_btn_count):
                    min_btn_count = btn_count + max_presses
                    min_btn_seq = [(btn, max_presses)] + btn_seq

        return min_btn_count, min_btn_seq

    return min_btns(target)


def min_buttons_to_joltage_3(joltage, buttons, idx):
    light_count = len(joltage)

    m = np.array([np.array([1 if i in btn else 0 for i in range(light_count)]) for btn in buttons]).T

    prob = pl.LpProblem(f'prob{idx}', pl.LpMinimize)

    vars = [pl.LpVariable(f'x{i}', lowBound=0, upBound=max(joltage), cat='Integer') for i in range(len(buttons))]

    prob += sum(vars) # objective - minimize sum

    for r, j in zip(m, joltage):
        # print(r)

        prob += ((sum([a * b for a, b in zip(r, vars)])) == j)

    print(prob)

    status = prob.solve()

    print(pl.LpStatus[status])

    vals = [pl.value(v) for v in vars]
    # print(vals)

    # print(np.array(joltage).reshape((light_count, 1)))
    return sum(vals), vals

def min_buttons_to_joltage_4(joltage, buttons):
    button_combination_sums =  [
            (len(pressed_btns), tuple(sum((1 for b in pressed_btns if i in b), start=0) for i in range(len(joltage))))
            for pressed_btns in itertools.chain(*(itertools.combinations(buttons, r) for r in range(0, len(buttons) + 1)))
        ]

    button_combination_dict = defaultdict(list)

                                    
    for cnt, btn_sum in button_combination_sums:
        button_combination_dict[tuple(n % 2 for n in btn_sum)].append((cnt, btn_sum))

    # print(button_combination_dict)


    @cache
    def min_buttons(target):
        # print(target)

        if any(n < 0 for n in target):
            return math.inf

        if all(n == 0 for n in target):
            return 0
        else:
            min_btns = math.inf

            for btn_count, pressed_sum in button_combination_dict[tuple(n % 2 for n in target)]:
                new_joltage = tuple(j - p for j, p in zip(target, pressed_sum))

                if all(n % 2 == 0 for n in new_joltage):
                    # print(pressed_sum, new_joltage)

                    curr_min_btns = btn_count + 2 * min_buttons(tuple(n // 2 for n in new_joltage))
                    min_btns = min(min_btns, curr_min_btns)

            return min_btns

    return min_buttons(tuple(joltage))

def gaussian_elim(m):
    pass

def min_buttons_to_joltage_5(joltage, buttons):
    light_count = len(joltage)

    m = np.array([np.array([1 if i in btn else 0 for i in range(light_count)]) for btn in buttons]).T
    x = np.array(joltage).reshape((light_count, 1))

    # print(joltage, buttons)
    # print(m, x)

    m_x = np.concatenate([m, x], axis=1)

    print(m_x)
    print(sp.linalg.lu(m_x, permute_l=True)[1])

    return 0
            
schematics = [parse_schem(line) for line in sys.stdin]

total_button_presses = 0
total_j_button_presses = 0

for i, (lights, buttons, joltage) in enumerate(schematics):
    # count, btns = min_buttons_to_target_2(lights, buttons)
    # total_button_presses += count

    # print(btns)

    # j_count, j_btns = min_buttons_to_joltage(joltage, buttons)
    # j_count, j_btns = min_buttons_to_joltage_2(joltage, buttons)
    # j_count, j_btns = min_buttons_to_joltage_3(joltage, buttons, i)
    j_count = min_buttons_to_joltage_5(joltage, buttons)

    print(j_count)
    # print()

    total_j_button_presses += j_count

    # print(j_btns)

print(total_button_presses)
print(total_j_button_presses)

