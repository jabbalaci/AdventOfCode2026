#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

discard """
  part1.nim worked

  I tried to extend that but this one doesn't solve Part 2.
"""

import std/strutils # strip, split, join
import std/strformat # &"Hello {name}!"
import std/sequtils # toSeq(iter), map, filter
import std/algorithm
import std/tables

type
  Point = object
    x, y: int

  InstType = enum
    UNKNOWN
    AT
    FROM
    BETWEEN

# ⌜Start: Instruction #######################################################
type Instruction = ref object
  id: string
  line: string
  words: seq[string]
  done: bool = false # if true, then the location of this point is known
  location = Point(x: -1, y: -1) # meaning: unknown
  offset = Point(x: 0, y: 0)
  instType: InstType
  dependsOn: seq[string]

proc newInstruction(line: string): Instruction =
  result = Instruction()
  result.line = line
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
  #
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
    let
      parts = result.words[0].split(",")
      x = parts[0].parseInt
      y = parts[1].parseInt
    #
    result.offset = Point(x: x, y: y)
  elif result.instType == BETWEEN:
    result.dependsOn.add(result.words[^3])
    result.dependsOn.add(result.words[^1])

proc hasAlternatives(self: Instruction): bool =
  '_' in self.id

proc `$`(self: Instruction): string =
  if self.isNil:
    "nil"
  else:
    let
      ok = "👍"
      notOk = "--"
    var sb = "("
    sb.add(&"'{self.line}'")
    sb.add(", done: ")
    if self.done:
      sb.add(ok)
    else:
      sb.add(notOk)
    if self.done:
      sb.add(&", location: {self.location}")
    if self.instType == FROM:
      sb.add(&", offset: {self.offset}")
    sb.add(&", type: {self.instType}")
    sb.add(&", deps: {self.dependsOn}")
    #
    sb.add(")")
    sb

# ⌞End: Instruction #########################################################

# ⌜Start: Machine ###########################################################
type Machine = object
  d: Table[string, Instruction]

proc getWordOccurrence(lines: seq[string]): Table[string, int] =
  for line in lines:
    let k = line.splitWhitespace[0]
    if k notin result:
      result[k] = 0
    inc result[k]

proc newMachine(fname: string): Machine =
  let lines = readFile(fname).strip.splitLines
  let wordOccurrence = getWordOccurrence(lines)
  var suffixes: Table[string, int]
  for line in lines:
    let parts = line.splitWhitespace
    var id = parts[0]
    let
      occurrence = wordOccurrence.getOrDefault(id, 1)
      inst = newInstruction(line)
    #
    if occurrence > 1:
      if id notin suffixes:
        suffixes[id] = 0
      inc suffixes[id]
      id = &"{id}_{suffixes[id]}"
    #
    result.d[id] = inst
  #

proc debug(self: Machine) =
  for k in self.d.keys.toSeq.sorted:
    echo &"{k}: {self.d[k]}"

# It returns either inst or all its alternatives.
# Ex.: inst.id is ABCD and it has no alternatives -> returns ABCD
#      if it has alternatives -> returns ABCD_1, ABCD_2, etc. (but not ABCD)
proc getAlternativesOf(self: Machine, key: string): seq[Instruction] =
  let realAlternatives = self.d.keys.toSeq.filterIt(it.startsWith(key & "_"))
  if realAlternatives.len == 0:
    result.add(self.d[key])
  else:
    for k in realAlternatives:
      result.add(self.d[k])

# The instruction can be solved if all its dependencies are already solved (i.e., done).
proc canBeSolved(self: Machine, inst: Instruction): bool =
  let numberOfDeps = inst.dependsOn.len
  var counter = 0
  for dep in inst.dependsOn:
    let alternatives = self.getAlternativesOf(dep)
    for alter in alternatives:
      if alter.done:
        inc counter
        break
      #
    #
  #
  counter == numberOfDeps

proc getASolvedAlternativeOf(self: Machine, key: string): Instruction =
  let alternatives = self.getAlternativesOf(key)
  for alter in alternatives:
    if alter.done:
      return alter
    #
  #
  assert false # we should never get here

proc solve(self: var Machine, inst: var Instruction) =
  # We call it when we know that it can be solved.
  if inst.instType == FROM:
    let
      key = inst.dependsOn[0]
      dep = self.getASolvedAlternativeOf(key)
    #
    inst.location.x = inst.offset.x + dep.location.x
    inst.location.y = inst.offset.y + dep.location.y
  elif inst.instType == BETWEEN:
    let
      key1 = inst.dependsOn[0]
      key2 = inst.dependsOn[1]
      dep1 = self.getASolvedAlternativeOf(key1)
      dep2 = self.getASolvedAlternativeOf(key2)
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
  # if this one is solved, then all the alternatives are solved:
  if inst.hasAlternatives():
    # echo &"# ID: {inst.id} has alternatives"
    var alternatives = self.getAlternativesOf(inst.id)
    for alter in alternatives.mitems:
      alter.location.x = inst.location.x
      alter.location.y = inst.location.y
      alter.done = true
    #
    # echo "# alternatives: ", inst.id
  #

# If the instruction has a missing dependence, then skip it.
proc hasMissingDep(self: Machine, inst: Instruction): bool =
  for dep in inst.dependsOn:
    if dep notin self.d:
      return true
    #
  #
  false

proc solveWhatYouCan(self: var Machine) =
  var changed = true
  while changed:
    changed = false
    for k, inst in self.d.mpairs:
      if self.hasMissingDep(inst):
        continue
      if inst.done:
        continue
      # else:
      if self.canBeSolved(inst):
        self.solve(inst) # will be done
        changed = true
      #
    #
  #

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
  m.solveWhatYouCan()
  m.debug()
  # echo m.getLocationOf("SHOVEL")

# ############################################################################

when isMainModule:
  main()
