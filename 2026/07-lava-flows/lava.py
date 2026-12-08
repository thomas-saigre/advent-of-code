from typing import Tuple
import re
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from matplotlib.gridspec import GridSpec


def parse_input(path:str):
    f = open(path, 'r')
    content = f.read()
    f.close()
    entries = content.split("\n")
    pos = {}
    for e in entries:
        words = e.split()
        key = words[0]
        pos[key] = words[1:]
    return pos

def re_parse_input(path:str):
    f = open(path, 'r')
    content  = f.read()
    f.close()
    matches = re.findall(f"[A-Z]+", content)
    sites = list(dict.fromkeys(matches))
    entries = content.split("\n")
    return entries, sites


def find_coord(element: str, computed: dict, pos: dict) -> Tuple[int, int]:
    # print(f"looking for coord of {element} ", end='')
    if element in computed:
        # print("Found !")
        return computed[element]
    # print("Not found, getting it...")
    if "at" in (words := pos[element]):
        coord = words[-1].split(',')
        computed[element] = (int(coord[0]), int(coord[1]))
    elif "between" in words:
        left = words[2]
        right = words[4]
        left_pos = find_coord(left, computed, pos)
        right_pos = find_coord(right, computed, pos)
        xElt = int((left_pos[0] + right_pos[0]) / 2)
        yElt = int((left_pos[1] + right_pos[1]) / 2)
        computed[element] = (xElt, yElt)
    elif "from" in words:
        delta = words[1].split(',')
        origin = words[-1]
        origin_coord = find_coord(origin, computed, pos)
        xElt = origin_coord[0] + int(delta[0])
        yElt = origin_coord[1] + int(delta[1])
        computed[element] = (xElt, yElt)
    else:
        raise Exception("Entry not supported")
    # print(f"{element} is at pos {computed[element]}")
    return computed[element]

def get_all_pos(entries, sites):
    d = {}
    for i, s in enumerate(sites):
        d[s] = i
    n = len(sites)
    # print(n)
    mat = np.zeros((0, n), dtype=complex)
    rhs = np.zeros(0, dtype=complex)

    for e in entries:
        equation = np.zeros(n)
        rhs = np.concat((rhs, [0]))

        words = e.split()
        idx = d[words[0]]
        equation[idx] = 1

        if "at" in words:   # (Ax, Ay) = (coord_x, coord_y)
            coord = words[-1].split(',')
            rhs[-1] = complex(int(coord[0]), int(coord[1]))

        elif "between" in words:    # A = (B+C)/2 <=> A - B/2 - C/2 = 0
            left = words[3]
            right = words[5]
            left_idx = d[left]
            right_idx = d[right]
            equation[left_idx] = -1/2
            equation[right_idx] = -1/2

        elif "from" in words:   # A = B + coord <=> A - B = coord
            delta = words[2].split(',')
            origin = words[-1]
            origin_idx = d[origin]
            equation[origin_idx] = -1
            rhs[-1] = complex(int(delta[0]), int(delta[1]))
        else:
            raise Exception("Entry not supported")

        mat = np.concatenate((mat, equation[np.newaxis, :]), axis=0)

    res = np.linalg.lstsq(mat, rhs)[0]
    # res = np.linalg.solve(mat, rhs)   # Not anymore : matrix is not square !

    for i, s in zip(["I", "II"], ["SHOVEL", "X"]):
        if s in d:
            idx = d[s]
            coord = res[idx]
            xs = np.real(coord)
            ys = np.imag(coord)
            print(f"Part {i}: {int(xs)},{int(ys)}")


def find_shovel(pos):
    computed = {}
    I = find_coord("SHOVEL", computed, pos)
    return I



# pos = parse_input("example.txt")
pos = parse_input("input.txt")
I = find_shovel(pos)
print("Part I:", f"{I[0]},{I[1]}")

# entries, sites = re_parse_input("example.txt")
entries, sites = re_parse_input("input.txt")
get_all_pos(entries, sites)