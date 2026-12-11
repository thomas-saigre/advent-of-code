
# input_filename = "small.txt"
# input_filename = "example.txt"
input_filename = "input.txt"
f = open(input_filename, 'r')
lines = f.readlines()
f.close()

acc = 2026
for line in lines:
    line = line[6:-1]
    if "if" in line:
        line = line + " else acc"
    acc = eval(line)
print("Part I :", acc)

def reverse_operation(line, res):
    # print("        ___ reverse", f"|{line}|")
    operands = line[6:].split()
    if operands[1] == '+':          # operation of type acc = acc + -359
        assert (operands[0] == "acc"), f"{operands} not of type acc = acc + X"
        # print(f"    it's a +, {res} - {operands[2]} = {res - int(operands[2])}")
        return res - int(operands[2])
    elif operands[1] == '-':        # operation of type acc = 3498 - acc
        assert operands[2] == "acc", f"{operands} not of type acc = X - acc"
        # print(f"    it's a -, {operands[0]} - res = {int(operands[0]) - res}")
        return int(operands[0]) - res
    else:
        assert False

def reverse_instruction(line, res):
    # print("  -> reversing", line, "from", res)
    if "if" in line:
        s = line.split("if")
        candidate = reverse_operation(s[0], res)
        if eval(s[1].replace("acc", str(candidate))):
            return [res] + [candidate]
        else:
            return [res]
    else:
        return [reverse_operation(line, res)]

def count_roots(lines, res=2026):
    n = 0
    # print(lines, len(lines))
    if len(lines) == 0:
        print(res)
        return 1
    prev = reverse_instruction(lines[-1][:-1], res)     # we remove newline char at the end of the line
    # print("prev", prev)
    # print("  prev :", prev)
    for p in prev:
        n += count_roots(lines[:-1], p)
    return n

# def count_roots(lines, res=2026, _depth=0):
#     indent = "    " * _depth

#     print(f"{indent}count_roots(res={res}, lines={lines})")

#     if len(lines) == 0:
#         print(f"{indent}  → base case, return 1 : {res}")
#         return 1

#     prev = reverse_instruction(lines[-1][:-1], res)
#     print(f"{indent}  prev = {prev}")

#     n = 0
#     for p in prev:
#         print(f"{indent}  → recurse with p={p}")
#         n += count_roots(lines[:-1], p, _depth + 1)

#     print(f"{indent}  ← return {n}")
#     return n

def get_roots(lines, values):
    if len(lines) == 0:
        return values
    s = set()
    print(len(lines), len(values))
    for v in values:
        prev = reverse_instruction(lines[-1][:-1], v)
        for p in prev:
            s.add(p)
    return get_roots(lines[:-1], s)

# n = count_roots(lines, 2026)
roots = get_roots(lines, {2026})
print(roots)
II = len(roots)
print("II =", II)
