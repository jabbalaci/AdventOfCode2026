#!/usr/bin/env python3

"""
This is a general solver. It can read any input and it creates
the necessary variables in a dictionary.
Unknown variables are also created on-the-fly.
Every line is converted to an equation and stored in `system`.

The input file contains some "fake" points whose position cannot be determined.
The line marked by an asterisk (*) is responsible for ignoring these fake points.
Otherwise, these fake points would cause the system to be unsolvable.
"""

import helper
import sympy as sp

points = {}
unknowns = []
system = []


def add_to_points(var_name: str) -> None:
    if var_name not in points:
        points[var_name] = (sp.symbols(f"{var_name}x"), sp.symbols(f"{var_name}y"))
        unknowns.append(points[var_name][0])
        unknowns.append(points[var_name][1])


def process_at(line: str) -> None:
    # ex.: A is at 10606,13707
    parts = line.split()
    var_name = parts[0]
    add_to_points(var_name)
    pieces = parts[-1].split(",")
    value_x = int(pieces[0])
    value_y = int(pieces[1])
    #
    system.append(sp.Eq(points[var_name][0], value_x))
    system.append(sp.Eq(points[var_name][1], value_y))


def process_from(line: str) -> None:
    # ex.: B is +17,-161 from A
    parts = line.split()
    var_name1 = parts[0]
    add_to_points(var_name1)
    var_name2 = parts[-1]
    add_to_points(var_name2)
    pieces = parts[2].split(",")
    offset_x = int(pieces[0])
    offset_y = int(pieces[1])
    #
    system.append(sp.Eq(points[var_name1][0], points[var_name2][0] + offset_x))
    system.append(sp.Eq(points[var_name1][1], points[var_name2][1] + offset_y))


def process_between(line: str) -> None:
    # ex.: SHOVEL is between F and C
    parts = line.split()
    pA = parts[0]
    add_to_points(pA)
    pB = parts[-3]
    add_to_points(pB)
    pC = parts[-1]
    add_to_points(pC)
    #
    system.append(sp.Eq(points[pA][0], (points[pB][0] + points[pC][0]) / 2))
    system.append(sp.Eq(points[pA][1], (points[pB][1] + points[pC][1]) / 2))


def process(line: str) -> None:
    if "at" in line:
        process_at(line)
    elif "from" in line:
        process_from(line)
    elif "between" in line:
        process_between(line)
    else:
        assert False  # we should never get here


def main() -> None:
    # fname = "example.txt"
    fname = "input.txt"
    lines = helper.read_lines(fname)
    for line in lines:
        process(line)
    #
    sol = dict(zip(unknowns, next(iter(sp.linsolve(system, unknowns)))))  # * (asterisk)
    print("SHOVEL:", sol[points["SHOVEL"][0]], sol[points["SHOVEL"][1]])
    print("X:", sol[points["X"][0]], sol[points["X"][1]])


##############################################################################

if __name__ == "__main__":
    main()
