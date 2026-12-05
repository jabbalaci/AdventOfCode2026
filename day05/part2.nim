#!/usr/bin/env nimbang
#nimbang-args c -d:nimCallDepthLimit=5000
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

discard """
  I had problems with this 2nd part, so I asked reddit:
  https://old.reddit.com/r/adventofcode/comments/1ydbxlk/2026_day_5_part_2_i_get_a_wrong_answer_for_the/

  I also had to increase the recursion limit. Notice the `-d:nimCallDepthLimit=5000` switch.
  Compilation:

  $ nim c -d:nimCallDepthLimit=5000 part2.nim
"""

import std/strutils # strip, split, join
import std/strformat # &"..."
import std/sequtils # toSeq(iter), map, filter
import std/intsets
import std/math

func lstrip*(s: string, chars: string): string =
  var bs: set[char] = {}
  for c in chars:
    bs = bs + {c}
  s.strip(leading = true, trailing = false, chars = bs)

proc input(prompt: string = ""): string =
  stdout.write(prompt)
  stdin.readLine()

const MAX_LENGTH = 4

# ⌜Start: Screen ############################################################
type Screen = object
  display: string = "0" # max. length: MAX_LENGTH digits

proc getIntValue(self: Screen): int =
  self.display.parseInt

proc newScreen(value: int): Screen =
  Screen(display: $value)

proc append(self: var Screen, text: string) =
  let newValue =
    if self.display == "0":
      text
    else:
      self.display & text #
  #
  if newValue.len <= MAX_LENGTH:
    self.display = newValue
  #
  assert self.display.len <= MAX_LENGTH

proc multiplyBy(self: var Screen, n: int) =
  let
    current = self.display.parseInt
    new_value = $(current * n)
  #
  if new_value.len <= MAX_LENGTH:
    self.display = new_value
  #
  assert self.display.len <= MAX_LENGTH

proc divideBy(self: var Screen, n: int) =
  let current = self.display.parseInt
  self.display = $(current div n)
  #
  assert self.display.len <= MAX_LENGTH

proc replace(self: var Screen, s1, s2: string) =
  self.display = self.display.replace(s1, s2)
  #
  assert self.display.len <= MAX_LENGTH

proc toOct(self: var Screen) =
  if self.display == "0":
    return
  # else:
  let
    current = self.display.parseInt
    new_value = toOct(current, 8).lstrip("0") # where 8 is the length of the octal string
  #
  if new_value.len <= MAX_LENGTH:
    self.display = new_value
  #
  assert self.display.len <= MAX_LENGTH

proc backspace(self: var Screen) =
  if self.display.len == 1:
    self.display = "0"
  else:
    self.display = self.display[0 ..< ^1]
  #
  assert self.display.len <= MAX_LENGTH

# ⌞End: Screen ##############################################################

# ⌜Start: Machine ###########################################################
type Machine = object
  line: string
  buttons: seq[string]
  foundValues: IntSet

proc newMachine(text: string): Machine =
  let parts = text.replace("[", "").replace("]", "").splitWhitespace
  Machine(line: text, buttons: parts)

proc execute(self: var Machine, button: string, screenValue: int): int =
  var screen = newScreen(screenValue)
  if button.all(isDigit):
    screen.append(button)
  elif button[0] == '*':
    let number = button[1 ..^ 1].parseInt
    screen.multiplyBy(number)
  elif button[0] == '/':
    let number = button[1 ..^ 1].parseInt
    screen.divideBy(number)
  elif "->" in button:
    let pieces = button.split("->")
    screen.replace(pieces[0], pieces[1])
  elif button == "oct":
    screen.toOct()
  elif button == "bksp":
    screen.backspace()
  else:
    assert false # we should never get here
  #
  screen.getIntValue

proc format(buttons: seq[string]): string =
  for btn in buttons:
    result.add(&"[{btn}]")

proc press(self: var Machine, button: string, currentValue: int) =
  # var presses = presses
  # presses.add(button)
  let newValue = self.execute(button, currentValue)
  # echo &"# {format(presses)}, screen: {currentValue} -> {newValue}"
  # discard input("Press ENTER...")
  if newValue in self.foundValues:
    return
  # else:
  self.foundValues.incl(newValue)
  for button in self.buttons:
    self.press(button, newValue)

proc start(self: var Machine) =
  # let presses: seq[string] = @[]
  self.foundValues.incl(0) # 0 added to found values
  for button in self.buttons:
    self.press(button, 0)
  #
  let result = self.foundValues.toSeq.sum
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
