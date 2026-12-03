#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

# Solution ver. 2, which will be better for Part 2.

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
  if i > lastIndex or j > lastIndex:
    return '.'
  # else:
  self.area[i][j]

proc doesItMakeASquare(self: Grid; tree1, tree2: Pair): bool =
  assert tree1[0] == tree2[0]
  let
    i = tree1[0]
    (j1, j2) = (tree1[1], tree2[1])
    diff = j2 - j1
  #
  self.getElem(i+diff, j1) == '#' and self.getElem(i+diff, j2) == '#'

proc findTreesToTheRight(self: Grid; i, j: int): seq[Pair] =
  # find trees in row i from column j+1 to the right
  let lastIndex = self.size - 1
  for col in j+1 .. lastIndex:
    if self.area[i][col] == '#':
      result.add((i, col))

proc start(self: Grid) =
  let lastIndex = self.size - 1
  var cnt = 0
  for i in 0 .. lastIndex:
    for j in 0 .. lastIndex:
      if self.area[i][j] == '#':
        let
          thisTree = (i, j)
          otherTrees: seq[Pair] = self.findTreesToTheRight(i, j)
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
    fname1 = "ex01.txt" # 1
    fname2 = "ex02.txt" # 1
    fname3 = "ex03.txt" # 1
    fname4 = "ex04.txt" # 1
    fname5 = "ex05.txt" # 2
    fname6 = "ex06.txt" # 2
    fname7 = "ex07.txt" # 2
    fname8 = "ex08.txt" # 2
    fname9 = "ex09.txt" # 5
    fname10 = "ex10.txt" # 30
    fname11 = "input.txt" # 427

  var grid = newGrid(fname11)
  # grid.show()
  # echo ""
  grid.start()

# ############################################################################

when isMainModule:
  main()
