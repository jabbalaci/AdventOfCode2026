#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join
import std/algorithm   # sorted(seq), reversed(seq)
import std/tables

let ShapeCosts = {
  '|': 2,
  '-': 3,
  'F': 5,
  '7': 7,
  'L': 11,
  'J': 13,
}.toTable

proc input(prompt: string = ""): string =
  stdout.write(prompt)
  stdin.readLine()

type
  # Don't change the order! We rely on this order later!
  Direction = enum
    Up,
    Right,
    Down,
    Left

# ⌜Start: Grid ##############################################################
type
  Row = string

  Grid = object
    area: seq[Row]
    lastIndex: int

proc newGrid(fname: string): Grid =
  let lines = readFile(fname).strip.splitLines
  result.area = lines
  assert result.area.len == result.area[0].len  # the area is quadratic
  result.lastIndex = result.area.len - 1

proc debug(self: Grid) =
  for row in self.area:
    echo row

proc getCharAt(self: Grid, i, j: int): char =
  if i < 0 or i > self.lastIndex or j < 0 or j > self.lastIndex:
    return '#'
  # else:
  self.area[i][j]

proc getLeftChar(self: Grid, i, j: int): char = self.getCharAt(i, j-1)
proc getRightChar(self: Grid, i, j: int): char = self.getCharAt(i, j+1)
proc getUpChar(self: Grid, i, j: int): char = self.getCharAt(i-1, j)
proc getDownChar(self: Grid, i, j: int): char = self.getCharAt(i+1, j)

proc getFreeDirections(self: Grid, i, j: int): seq[Direction] =
  # The return value must be sorted! Respect the order of the enum Direction.
  let
    up_ch = self.getUpChar(i, j)
    down_ch = self.getDownChar(i, j)
    left_ch = self.getLeftChar(i, j)
    right_ch = self.getRightChar(i, j)
  #
  # to distribute '-' and '|' connections
  var existing_connections: seq[Direction]
  if up_ch in "|F7": existing_connections.add(Up)
  if right_ch in "-7J": existing_connections.add(Right)
  if down_ch in "|LJ": existing_connections.add(Down)
  if left_ch in "-FL": existing_connections.add(Left)
  if existing_connections.len == 2:
    return existing_connections
  #
  if up_ch in ".|F7": result.add(Up)
  if right_ch in ".-7J": result.add(Right)
  if down_ch in ".|LJ": result.add(Down)
  if left_ch in ".-FL": result.add(Left)

proc start(self: var Grid) =
  var changed = true
  while changed:
    changed = false
    for i in 0 .. self.lastIndex:
      for j in 0 .. self.lastIndex:
        let c = self.area[i][j]
        if c != '.':
          continue
        # else:
        let dirs = self.getFreeDirections(i, j)
        assert dirs.isSorted()
        if dirs.len != 2:  # we want to connect exactly two directions
          continue
        # else:
        let
          (dir1, dir2) = (dirs[0], dirs[1])
          up_ch = self.getUpChar(i, j)
          right_ch = self.getRightChar(i, j)
          down_ch = self.getDownChar(i, j)
          left_ch = self.getLeftChar(i, j)
        #
        if dir1 == Up and dir2 == Right:
          if left_ch in "-FL" or down_ch in "|LJ":
            continue
          self.area[i][j] = 'L'
        elif dir1 == Up and dir2 == Left:
          if right_ch in "-7J" or down_ch in "|LJ":
            continue
          self.area[i][j] = 'J'
        elif dir1 == Down and dir2 == Left:
          if up_ch in "|F7" or right_ch in "-7J":
            continue
          self.area[i][j] = '7'
        elif dir1 == Right and dir2 == Down:
          if left_ch in "-FL" or up_ch in "|F7":
            continue
          self.area[i][j] = 'F'
        elif dir1 == Right and dir2 == Left:
          if up_ch in "|F7" or down_ch in "|LJ":
            continue
          self.area[i][j] = '-'
        elif dir1 == Up and dir2 == Down:
          if left_ch in "-FL" or right_ch in "-7J":
            continue
          self.area[i][j] = '|'
        else:
          assert false  # we should never get here
        #
        changed = true
        if false:
          echo "---"
          self.debug()
          discard input("Press ENTER...")
      # for j
    # for i
  # while

proc getPrintTime(self: Grid): int =
  for i in 0 .. self.lastIndex:
    for j in 0 .. self.lastIndex:
      let
        c = self.area[i][j]
        value = ShapeCosts.getOrDefault(c, 0)
      #
      result += value * (1 + i + j * 1000)
    #
  #

proc prettyPrint(self: Grid) =
  # ⌜ ⌝ ⌞ ⌟
  for i in 0 .. self.lastIndex:
    for j in 0 .. self.lastIndex:
      let c = self.area[i][j]
      stdout.write case c
        of 'F': "┌"
        of '7': "┐"
        of 'L': "└"
        of 'J': "┘"
        of '.': "·"
        of '#': "█"
        of '-': "─"
        of '|': "│"
        else: $c
    #
    echo ""
  #

proc count(self: Grid, c: char): int =
  for row in self.area:
    result += row.count(c)

# ⌞End: Grid ################################################################

proc main() =
  # let fname = "example1.txt"  # 290_521
  # let fname = "example2.txt"  # 50_104
  # let fname = "example3.txt"  # 1_853_455
  let fname = "input.txt"       # 7_942_478_303

  var grid = newGrid(fname)
  # grid.debug()
  grid.start()
  # grid.prettyPrint()
  let result = grid.getPrintTime()
  echo result
  # echo "# Number of dots: ", grid.count('.')

# ############################################################################

when isMainModule:
  main()
