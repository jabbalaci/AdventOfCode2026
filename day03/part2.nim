#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

# part1b.nim had to be modified just slightly

import std/strutils # strip, split, join

type
  Pair = (int, int)

# ⌜Start: Grid ##############################################################
type
  Row = string

  Grid = object
    area: seq[Row]
    size: int  # dimension of the grid, size x size

proc newGrid(fname: string): Grid =
  let content = readFile(fname).strip.splitLines
  assert content.len == content[0].len
  Grid(area: content, size: content.len)

proc debug(self: Grid) =
  echo "Rows: ", self.area.len
  echo "Columns: ", self.area[0].len

proc show(self: Grid) =
  for row in self.area:
    echo row

proc getElem(self: Grid; i, j: int): char =
  # if (i, j) is outside of the grid: return '.'; otherwise return what's there
  let lastIndex = self.size - 1
  if i < 0 or i > lastIndex or j < 0 or j > lastIndex:
    return '.'
  # else:
  self.area[i][j]

proc doesItMakeASquare(self: Grid; tree1, tree2: Pair): bool =
  let
    (i1, i2) = (tree1[0], tree2[0])
    (j1, j2) = (tree1[1], tree2[1])
    diffX = j2 - j1
    diffY = i2 - i1
  #
  self.getElem(i1 + diffX, j1 - diffY) == '#' and self.getElem(i2 + diffX, j2 - diffY) == '#'

proc findTreesToTheRightAndDown(self: Grid; i, j: int): seq[Pair] =
  # We are at (i, j). Scan the area for trees to the right and down.
  # But don't scan below (i, j), i.e. skip column j.
  let lastIndex = self.size - 1
  for row in i .. lastIndex:
    for col in j+1 .. lastIndex:
      if self.area[row][col] == '#':
        result.add((row, col))

proc start(self: Grid) =
  let lastIndex = self.size - 1
  var cnt = 0
  for i in 0 .. lastIndex:
    for j in 0 .. lastIndex:
      if self.area[i][j] == '#':
        let
          thisTree = (i, j)
          otherTrees: seq[Pair] = self.findTreesToTheRightAndDown(i, j)
        for other in otherTrees:
          if self.doesItMakeASquare(thisTree, other):
            inc cnt
          #
        #
      #
    #
  #
  echo cnt

# ⌞End: Grid ################################################################

proc main() =
  let
    fname1 = "ex20.txt" # 1
    fname2 = "ex21.txt" # 1
    fname3 = "ex22.txt" # 1
    fname4 = "ex23.txt" # 1
    fname5 = "ex24.txt" # 6
    fname6 = "ex25.txt" # 6
    fname7 = "ex26.txt" # 5
    fname8 = "ex27.txt" # 196
    fname9 = "input.txt" # 2675

  var grid = newGrid(fname9)
  # grid.show()
  # echo ""
  grid.start()

# ############################################################################

when isMainModule:
  main()
