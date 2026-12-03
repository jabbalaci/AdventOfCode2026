#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

# Original solution; works well.

import std/strutils # strip, split, join

type
  Pair = (int, int)

iterator combinations(li: seq[int]): Pair =
  for i in 0 ..< li.high:
    for j in i+1 .. li.high:
      yield (li[i], li[j])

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

proc collectTreePositions(self: Grid, row: Row): seq[int] =
  for idx, c in row:
    if c == '#':
      result.add(idx)

proc getElem(self: Grid; i, j: int): char =
  # if (i, j) is outside of the grid: return '.'; otherwise return what's there
  let lastIndex = self.size - 1
  if i > lastIndex or j > lastIndex:
    return '.'
  # else:
  self.area[i][j]

proc doesItMakeASquare(self: Grid, rowIdx: int, pair: Pair): bool =
  let
    i = rowIdx
    (j1, j2) = pair
    diff = j2 - j1
  #
  self.getElem(i+diff, j1) == '#' and self.getElem(i+diff, j2) == '#'

proc start(self: Grid) =
  var cnt = 0
  for idx, row in self.area:
    let positions = self.collectTreePositions(row)
    # echo &"Row {idx+1}:"
    for comb in combinations(positions):
      let status = self.doesItMakeASquare(idx, comb)
      # echo comb, ": ", status
      if status:
        inc cnt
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
