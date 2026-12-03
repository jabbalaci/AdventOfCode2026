#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

# for part1a.nim

type
  Pair = (int, int)

# proc combinations(li: seq[int]): seq[Pair] =
#   for i in 0 ..< li.high:
#     for j in i+1 .. li.high:
#       result.add((li[i], li[j]))

iterator combinations(li: seq[int]): Pair =
  for i in 0 ..< li.high:
    for j in i+1 .. li.high:
      yield (li[i], li[j])

proc main() =
  let numbers = @[0, 2, 4, 9]
  for comb in combinations(numbers):
    echo comb

# ############################################################################

when isMainModule:
  main()
