#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join
import std/strformat # &"Hello {name}!"
import std/tables

type
  Point = object
    x: int = -1 # -1: not yet set
    y: int = -1 # -1: not yet set

  InstType = enum
    UNKNOWN
    AT
    FROM
    BETWEEN

# ⌜Start: Instruction #######################################################
type Instruction = ref object
  id: string
  words: seq[string]
  done: bool = false # if true, then the location of this point is known
  location: Point
  instType: InstType
  dependsOn: seq[string]

proc newInstruction(line: string): Instruction =
  result = Instruction()
  let parts = line.splitWhitespace
  result.id = parts[0]
  result.words = parts[2 ..^ 1]
  if result.words[0] == "at":
    result.instType = AT
  elif result.words[^2] == "from":
    result.instType = FROM
  elif result.words[0] == "between":
    result.instType = BETWEEN
  assert result.instType != UNKNOWN
  if result.instType == AT:
    let
      parts = result.words[^1].split(",")
      x = parts[0].parseInt
      y = parts[1].parseInt
    #
    result.location = Point(x: x, y: y)
    result.done = true
  elif result.instType == FROM:
    result.dependsOn.add(result.words[^1])
  elif result.instType == BETWEEN:
    result.dependsOn.add(result.words[^3])
    result.dependsOn.add(result.words[^1])

proc `$`(self: Instruction): string =
  if self.isNil:
    "nil"
  else:
    $self[]

# ⌞End: Instruction #########################################################

# ⌜Start: Machine ###########################################################
type Machine = object
  d: Table[string, Instruction]

proc newMachine(fname: string): Machine =
  let lines = readFile(fname).strip.splitLines
  for line in lines:
    let
      parts = line.splitWhitespace
      id = parts[0]
      inst = newInstruction(line)
    #
    result.d[id] = inst
  #

proc debug(self: Machine) =
  for k, v in self.d.pairs:
    echo &"{k}: {v}"

proc finished(self: Machine): bool =
  self.d["SHOVEL"].done

proc canBeSolved(self: Machine, inst: Instruction): bool =
  for dep in inst.dependsOn:
    if not self.d[dep].done:
      return false
    #
  #
  true

proc solve(self: var Machine, inst: var Instruction) =
  if inst.instType == FROM:
    let
      other = self.d[inst.dependsOn[0]]
      parts = inst.words[0].split(",")
      x = parts[0].parseInt
      y = parts[1].parseInt
    #
    inst.location.x = x + other.location.x
    inst.location.y = y + other.location.y
  elif inst.instType == BETWEEN:
    let
      dep1 = self.d[inst.dependsOn[0]]
      dep2 = self.d[inst.dependsOn[1]]
      x1 = dep1.location.x
      y1 = dep1.location.y
      x2 = dep2.location.x
      y2 = dep2.location.y
      diffX = (x1 - x2).abs div 2
      diffY = (y1 - y2).abs div 2
    #
    inst.location.x = min(x1, x2) + diffX
    inst.location.y = min(y1, y2) + diffY
  #
  inst.done = true

proc isFake(self: Machine, inst: Instruction): bool =
  for dep in inst.dependsOn:
    if dep notin self.d:
      return true
    #
  #
  false

proc start(self: var Machine) =
  # var cnt = 0
  while not self.finished():
    for k, inst in self.d.mpairs:
      if self.isFake(inst):
        continue
      if inst.done:
        continue
      # else:
      if self.canBeSolved(inst):
        self.solve(inst) # will be done
        # inc cnt
        # if cnt == 4:
        # return

proc getLocationOf(self: Machine, id: string): string =
  let
    obj = self.d[id]
    x = obj.location.x
    y = obj.location.y
  #
  &"{x},{y}"

# ⌞End: Machine #############################################################

proc main() =
  # let fname = "example.txt"
  let fname = "input.txt"

  var m = newMachine(fname)
  m.start()
  # m.debug()
  echo m.getLocationOf("SHOVEL")

# ############################################################################

when isMainModule:
  main()
