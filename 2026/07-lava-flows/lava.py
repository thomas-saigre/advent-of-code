from typing import Tuple
import re
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from matplotlib.gridspec import GridSpec


def plot_matrix_with_values(mat, rhs=None, fmt_mat="{:.2g}", fmt_rhs="{:.0f}",
                             cmap_mat="coolwarm", cmap_rhs="viridis"):
    mat = np.asarray(mat, dtype=float)
    n, m = mat.shape

    if rhs is not None:
        rhs = np.asarray(rhs, dtype=float).reshape(-1, 1)

    fig = plt.figure()#figsize=(m * 0.9 + (2.5 if rhs is not None else 1), n * 0.8 + 1))
    width_ratios = [m, 0.6] if rhs is not None else [m]
    gs = GridSpec(1, len(width_ratios), width_ratios=width_ratios, wspace=0.05)

    # --- Matrice ---
    ax_mat = fig.add_subplot(gs[0, 0])
    vmax = np.abs(mat).max() or 1
    im_mat = ax_mat.imshow(mat, cmap=cmap_mat, vmin=-vmax, vmax=vmax, aspect="equal")

    for i in range(n):
        for j in range(m):
            val = mat[i, j]
            rel = (val + vmax) / (2 * vmax)
            color = "white" if rel < 0.25 or rel > 0.85 else "black"
            ax_mat.text(j, i, fmt_mat.format(val), ha="center", va="center",
                        color=color, fontsize=10)

    ax_mat.set_xticks(range(m))
    ax_mat.set_yticks(range(n))
    ax_mat.set_title("A")
    cb_mat = fig.colorbar(im_mat, ax=ax_mat, fraction=0.046, pad=0.04)

    # --- RHS (échelle totalement différente) ---
    if rhs is not None:
        ax_rhs = fig.add_subplot(gs[0, 1])
        # aspect="auto" : la cellule prend la hauteur de la ligne, pas une taille carrée forcée
        im_rhs = ax_rhs.imshow(rhs, cmap=cmap_rhs, aspect="auto")
        ax_rhs.set_ylim(ax_mat.get_ylim())  # mêmes limites de lignes -> même taille de case

        norm = plt.Normalize(rhs.min(), rhs.max())
        for i in range(n):
            val = rhs[i, 0]
            color = "white" if norm(val) < 0.5 else "black"
            ax_rhs.text(0, i, fmt_rhs.format(val), ha="center", va="center",
                        color=color, fontsize=10)

        ax_rhs.set_xticks([0])
        ax_rhs.set_xticklabels(["rhs"])
        ax_rhs.set_yticks([])

        cb_rhs = fig.colorbar(im_rhs, ax=ax_rhs, fraction=0.2, pad=0.1)
        # notation normale, pas scientifique, avec séparateur de milliers
        cb_rhs.ax.yaxis.set_major_formatter(
            mticker.FuncFormatter(lambda x, pos: f"{x:,.0f}".replace(",", " "))
        )

    plt.show()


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
    def get_indices(s):
        i = d[s]
        return 2*i, 2*i+1
    n = len(sites)
    print(n)
    mat = np.eye(2*n)   # x and y coordinate
    rhs = np.zeros(2*n)
    for e in entries:
        words = e.split()
        idx, idy = get_indices(words[0])
        if "at" in words:
            coord = words[-1].split(',')
            rhs[idx] = int(coord[0])
            rhs[idy] = int(coord[1])
        elif "between" in words:
            left = words[3]
            right = words[5]
            leftx, lefty = get_indices(left)
            rightx, righty = get_indices(right)
            mat[idx, leftx] = -1/2
            mat[idx, rightx] = -1/2
            mat[idy, lefty] = -1/2
            mat[idy, righty] = -1/2
        elif "from" in words:
            delta = words[2].split(',')
            origin = words[-1]
            originx, originy = get_indices(origin)
            mat[idx, originx] = -1
            mat[idy, originy] = -1
            rhs[idx] = int(delta[0])
            rhs[idy] = int(delta[1])
        else:
            raise Exception("Entry not supported")

    res = np.linalg.solve(mat, rhs)
    for s in ["SHOVEL", "X"]:
        if s in d:
            idx, idy = get_indices(s)
            print(f"{s} is located in {int(res[idx])},{int(res[idy])}")

    # plot_matrix_with_values(mat, rhs)




import numpy as np
import matplotlib.pyplot as plt




def find_shovel(pos):
    computed = {}
    I = find_coord("SHOVEL", computed, pos)
    # JHH is between X and WQG
    # print(find_coord("JHH", computed, pos))
    # II = find_coord("X", computed, pos)
    return I



pos = parse_input("example.txt")
# pos = parse_input("input.txt")
I = find_shovel(pos)
print("Part I :", f"{I[0]},{I[1]}")

entries, sites = re_parse_input("input.txt")
get_all_pos(entries, sites)
# re_parse_input("input.txt")