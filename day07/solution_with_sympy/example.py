#!/usr/bin/env python3

"""
See https://pythonadventures.wordpress.com/2024/12/13/how-to-solve-a-two-variable-equation-with-sympy/

Here I solve the example from `example.txt` manually, i.e. the necessary
variables are created by hand.
This is not a general solver. This program solves just one problem that is in `example.txt`.
"""

import sympy as sp


def main():
    Ax, Ay, Bx, By, Cx, Cy, Ex, Ey, Gx, Gy, Hx, Hy, SHOVELx, SHOVELy, Fx, Fy, Dx, Dy = sp.symbols(
        "Ax Ay Bx By Cx Cy Ex Ey Gx Gy Hx Hy SHOVELx SHOVELy Fx Fy Dx Dy"
    )
    unknowns = [
        Ax,
        Ay,
        Bx,
        By,
        Cx,
        Cy,
        Ex,
        Ey,
        Gx,
        Gy,
        Hx,
        Hy,
        SHOVELx,
        SHOVELy,
        Fx,
        Fy,
        Dx,
        Dy,
    ]
    system = [
        sp.Eq(Ax, 10606),
        sp.Eq(Ay, 13707),
        sp.Eq(Bx, Ax + 17),
        sp.Eq(By, Ay - 161),
        sp.Eq(Dx - 91, Cx),
        sp.Eq(Dy + 60, Cy),
        sp.Eq(Ex, 10379),
        sp.Eq(Ey, 13888),
        sp.Eq(Hx + 0, Gx),
        sp.Eq(Hy - 0, Gy),
        sp.Eq(SHOVELx, (Fx + Cx) / 2),
        sp.Eq(SHOVELy, (Fy + Cy) / 2),
        sp.Eq(Fx, 9960),
        sp.Eq(Fy, 13817),
        sp.Eq(Dx, (Ex + Bx) / 2),
        sp.Eq(Dy, (Ey + By) / 2),
    ]
    sol = dict(zip(unknowns, next(iter(sp.linsolve(system, unknowns)))))
    print(sol[SHOVELx], sol[SHOVELy])  # 10185 13797


##############################################################################

if __name__ == "__main__":
    main()
