#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join

# ⌜Start: Machine ###########################################################
type
  Pieces = seq[string]

  Machine = object
    instructions: seq[Pieces]
    acc: int

proc newMachine(fname: string, initValue: int): Machine =
  let lines = readFile(fname).strip.splitLines
  for line in lines:
    result.instructions.add(line.splitWhitespace)
  #
  result.acc = initValue

proc start(self: var Machine) =
  for parts in self.instructions:
    var condition = true
    if "if" in parts:
      let
        operation = parts[^2]
        value = parts[^1].parseInt
      case operation
        of "<":
          if not (self.acc < value): condition = false
        of ">":
          if not (self.acc > value): condition = false
      #
    #
    if condition:
      var
        s1 = parts[2]
        operator = parts[3]
        s2 = parts[4]
      let
        value1 = block:
          if s1 == "acc":
            self.acc
          else:
            s1.parseInt
        value2 = block:
          if s2 == "acc":
            self.acc
          else:
            s2.parseInt
      #
      case operator
        of "+": self.acc = value1 + value2
        of "-": self.acc = value1 - value2
      #
    # if
  # for

# ⌞End: Machine #############################################################

proc main() =
  # let fname = "example.txt"  # init: acc <- 2026; then result is 3545
  let fname = "input.txt"  # init: acc <- 2026; then result is ???

  var m = newMachine(fname, 2026)
  m.start()
  echo m.acc

# ############################################################################

when isMainModule:
  main()
