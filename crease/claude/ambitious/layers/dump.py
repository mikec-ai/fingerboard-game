"""Write a program in the text format read by check.mjs."""
def dump(path, n, K, target, program):
    with open(path, 'w') as f:
        f.write(f'{n} {K}\n')
        f.write((target if isinstance(target, str) else ''.join('M' if x == 1 else 'V' for x in target)) + '\n')
        for ph in program:
            f.write(' '.join(f'{H},{s}' for H, s in ph) + '\n')
