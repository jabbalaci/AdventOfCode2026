#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join
import std/sequtils # toSeq(iter), map, filter
import std/intsets
import std/math

import pkg/itertools


func lstrip*(s: string, chars: string): string =
  var bs: set[char] = {}
  for c in chars:
    bs = bs + {c}
  s.strip(leading=true, trailing=false, chars=bs)

# ⌜Start: Screen ############################################################
type
  Screen = object
    display: string = "0"

proc append(self: var Screen, text: string) =
  if self.display == "0":
    self.display = text
  else:
    self.display.add(text)

proc multiplyBy(self: var Screen, n: int) =
  let current = self.display.parseInt
  self.display = $(current * n)

proc divideBy(self: var Screen, n: int) =
  let current = self.display.parseInt
  self.display = $(current div n)

proc replace(self: var Screen; s1, s2: string) =
  self.display = self.display.replace(s1, s2)

proc toOct(self: var Screen) =
  if self.display == "0":
    return
  # else:
  let current = self.display.parseInt
  self.display = toOct(current, 8).lstrip("0")    # where 8 is the length of the octal string

proc backspace(self: var Screen) =
  if self.display.len == 1:
    self.display = "0"
  else:
    self.display = self.display[0 ..< ^1]

# ⌞End: Screen ##############################################################

# ⌜Start: Machine ###########################################################
type
  Machine = object
    line: string
    parts: seq[string]

proc newMachine(text: string): Machine =
  let parts = text.replace("[", "").replace("]", "").splitWhitespace
  Machine(line: text, parts: parts)

proc collectVariations(self: Machine): seq[seq[string]] =
  for length in 1 .. 3:
    for e in product(self.parts, length):
      result.add(e)

proc evaluate(self: Machine, instructions: seq[string]): int =
  var screen = Screen()
  # echo instructions
  for inst in instructions:
    if inst.all(isDigit):
      screen.append(inst)
    elif inst[0] == '*':
      let number = inst[1..^1].parseInt
      screen.multiplyBy(number)
    elif inst[0] == '/':
      let number = inst[1..^1].parseInt
      screen.divideBy(number)
    elif "->" in inst:
      let pieces = inst.split("->")
      screen.replace(pieces[0], pieces[1])
    elif inst == "oct":
      screen.toOct()
    elif inst == "bksp":
      screen.backspace()
    else:
      assert false  # we should never get here
    #
  #
  result = screen.display.parseInt

proc start(self: Machine) =
  let variations = self.collectVariations()
  var bag: IntSet
  for variation in variations:
    let value = self.evaluate(variation)
    bag.incl(value)
  #
  let result = bag.toSeq.sum
  echo result

# ⌞End: Machine #############################################################

proc main() =
  let
    example = "[9] [*9] [/2] [1->9] [oct] [bksp]"
    real_input = "[0->9] [5] [1->9] [oct] [*7] [bksp] [7] [*9] [/3]"

  # var m = newMachine(example)
  var m = newMachine(real_input)
  m.start()

# ############################################################################

when isMainModule:
  main()
