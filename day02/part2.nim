#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join
import std/tables

#                v
const pattern = "roygbv"

proc calculate_distance(inst: string): int =
  var i = 0
  for c in inst:
    if c == pattern[i]:  # small optimization; made it a little bit faster
      result += pattern.len
      continue
    # else:
    inc i; if i > pattern.high: i = 0
    inc result
    while pattern[i] != c:
      inc i; if i > pattern.high: i = 0
      inc result
    #
  #

proc rearrange(old: string): string =
  var d: Table[char, int]
  for c in old:
    if c notin d:
      d[c] = 0
    inc d[c]
  #
  let order = "rvbgyo"
  for c in order:
    result.add(c.repeat(d.getOrDefault(c, 0)))


proc main() =
  let
    ex1 = "rybryb" # -> rrbbyy: 32
    ex2 = "vrvbvg" # -> rvvvbg: 33
    ex3 = "groovyyoyo" # 55
    ex4 = "roygbvroygbvroygbv" # 103
    input = readFile("input.txt").strip

  let program = rearrange(input)
  # echo program
  let dist = calculate_distance(program)
  echo dist

# ############################################################################

when isMainModule:
  main()
