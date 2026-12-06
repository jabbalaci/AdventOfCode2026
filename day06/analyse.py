#!/usr/bin/env python3


def main():
    # fname = "example.txt"
    fname = "input.txt"

    bag = set()
    with open(fname) as f:
        for line in f:
            line = line.rstrip("\n")
            line = line.replace("-", ",")
            parts = line.split(",")
            for p in parts:
                bag.add(int(p))
            #
        #
    #
    print(sorted(bag))
    print()
    print(len(bag))  # the input is a 41 x 41 grid


##############################################################################

if __name__ == "__main__":
    main()
