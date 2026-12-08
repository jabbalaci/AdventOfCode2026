I could solve Part 1.

Part 2 caused a problem. After a day, I searched for some help
and found this thread: https://old.reddit.com/r/adventofcode/comments/1yez2i0/2026_day_7_part_2_why_your_solution_for_part_2/

Over there, I found this small example:

    A is at 0,0
    A is between SHOVEL and X
    SHOVEL is 10,10 from X

If you do a naive approach, the position of SHOVEL and X cannot
be figured out. Though it has a solution:

    X: -5,-5
    SHOVEL: 5,5

That is: `input.txt` is tricky.

Then it turned out that the exercise can be written as a linear equation system,
where every point can be represented by two variables. Point A can be turned to Ax and Ay.
That is:

    Ax = 0
    Ay = 0
    Ax = (SHOVELx + Xx) / 2
    Ay = (SHOVELy + Xy) / 2
    Xx + 10 = SHOVELx
    Xy + 10 = SHOVELy

Python's sympy library can solve this, and actually I already used it
in a previous AoC: https://pythonadventures.wordpress.com/2024/12/13/how-to-solve-a-two-variable-equation-with-sympy/

I admit that I don't deserve a full star for Part 2. Maybe a half star :)
