#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/algorithm   # sorted(seq), reversed(seq)
import std/math
import std/sequtils    # toSeq(iter), map, filter
import std/strutils    # strip, split, join
import std/sugar       # =>, collect:
import std/tables

type
  Pair = (int, int)

proc main() =
  # let fname = "example.txt"
  let fname = "input.txt"
  let numbers = readFile(fname).strip.splitLines.map(parseInt)
  var d: Table[int, int]
  for n in numbers:
    if n notin d:
      d[n] = 0
    inc d[n]
  #
  var elems: seq[Pair]
  for k, v in d.pairs:
    elems.add((k, v))
  #
  elems.sort((t1, t2) => t1[1] - t2[1], Descending)
  let result = elems[0 ..< 3].mapIt(it[0]).prod
  echo result

# ############################################################################

when isMainModule:
  main()
