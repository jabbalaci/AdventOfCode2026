#!/usr/bin/env python3

from collections import Counter
from math import prod

import helper


def main():
    # fname = "example.txt"
    fname = "input.txt"
    numbers = helper.read_lines_as_ints(fname)
    cnt = Counter(numbers)
    ordered = cnt.most_common()
    result = prod([t[0] for t in ordered[-3:]])
    print(result)


##############################################################################

if __name__ == "__main__":
    main()
