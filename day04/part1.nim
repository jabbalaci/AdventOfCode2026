#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join

# ⌜Start: Barcode ###########################################################
type
  Barcode = object
    line: string

proc newBarcode(s: string): Barcode =
  Barcode(line: s)

proc show(self: Barcode) =
  echo self.line

proc getNumberOfDifferentChars(self: Barcode): int =
  var bag: set[char]
  for c in self.line:
    bag.incl(c)
  #
  bag.excl('?')
  bag.len

proc tryLength(self: Barcode, size: int): bool =
  for start in 0 ..< size:
    var pos = start
    var chars: set[char]
    while pos < self.line.len:
      chars.incl(self.line[pos])
      pos += size
    #
    chars.excl('?')
    if chars.len > 1:
      return false
    #
  #
  return true

proc getInstructionLength(self: Barcode): int =
  let differentChars = self.getNumberOfDifferentChars()
  # echo "# different chars: ", differentChars
  if differentChars <= 1:
    return 1
  # else:
  for size in differentChars .. self.line.len:
    let status = self.tryLength(size)
    if status:
      # echo &"# length {size} is good"
      return size
  #
  return self.line.len

# ⌞End: Barcode #############################################################


proc main() =
  let
    barcode1 = "rgbrgbrgbr"  # 3, rgb
    barcode2 = "?rv"         # 2, vr
    barcode3 = "o??v???y"    # 5, ovyvo
    barcode4 = "??bg?v??"    # 4, bvbg
    barcode5 = "??b?????"    # 1, b
    barcode6 = "???"         # 1, r
    # ---
    barcode7 = "rgb"         # 3, rgb

  # let bc = newBarcode(barcode7)
  # bc.show()
  # let result = bc.getInstructionLength()
  # echo "Result: ", result

  let lines = readFile("input.txt").strip.splitLines
  var cnt = 0
  for line in lines:
    let bc = newBarcode(line)
    cnt += bc.getInstructionLength()
  #
  echo cnt

# ############################################################################

when isMainModule:
  main()
