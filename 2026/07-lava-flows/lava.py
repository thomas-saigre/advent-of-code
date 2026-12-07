from typing import Tuple

def parse_input(path:str):
    f = open(path, 'r')
    content = f.read()
    entries = content.split("\n")
    pos = {}
    for e in entries:
        words = e.split()
        key = words[0]
        pos[key] = words[1:]
    return pos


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
        raise Exception("Negative numbers are not allowed")
    # print(f"{element} is at pos {computed[element]}")
    return computed[element]




def find_shovel(pos):
    computed = {}
    I = find_coord("SHOVEL", computed, pos)
    # JHH is between X and WQG
    # print(find_coord("JHH", computed, pos))
    # II = find_coord("X", computed, pos)
    return I



# pos = parse_input("example.txt")
pos = parse_input("input.txt")
I = find_shovel(pos)
print("Part I :", f"{I[0]},{I[1]}")