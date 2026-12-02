#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join

#                v
const pattern = "roygbv"
#                ^

proc calculate_distance(inst: string): int =
  var i = 0
  for c in inst:
    if c == pattern[i]:  # small optimization; doesn't really change anything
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

proc main() =
  let
    ex1 = "o" # 1
    ex2 = "r" # 6
    ex3 = "obbvb" # 16
    ex4 = "roygbv" # 11
    ex5 = "vbgyor" # 30
    ex6 = "vvvvvv" # 35
    input = readFile("input.txt").strip

  let dist = calculate_distance(input)
  echo dist

# ############################################################################

when isMainModule:
  main()
