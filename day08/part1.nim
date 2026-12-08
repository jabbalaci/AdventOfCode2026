#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

import std/strutils # strip, split, join
import std/strformat # &"Hello {name}!"
import std/sequtils # toSeq(iter), map, filter
#import std/sugar       # =>, collect:
#import std/math        # sum
#import std/algorithm   # sorted(seq), reversed(seq)
#import std/tables
#import std/sets

# import pykot
# import pykot/[console, converters, euler, fs, functional,
#               pretty, process, jrandom, strings, jsystem, types, web]

proc read_input(fname: string): (string, int, int) =
  let
    lines = readFile(fname).strip.splitLines
    s = lines[0].split(":")[^1].strip
    a = lines[1].split(":")[^1].strip.parseInt
    b = lines[2].split(":")[^1].strip.parseInt
  #
  (s, a, b)

proc get_result(seed: string, passwd_start, passwd_length: int): string =
  var s = seed
  let desired_length = passwd_start + passwd_length
  var n = 0
  while s.len < desired_length:
    inc n
    for i in countdown(n - 1 + n - 1, n - 1):
      s.add(s[i])
  #
  let idx = passwd_start - 1
  s[idx ..< idx + passwd_length]

proc main() =
  # let fname = "example.txt"
  let fname = "input.txt"
  let (seed, passwd_start, passwd_length) = read_input(fname)
  let result = get_result(seed, passwd_start, passwd_length)
  echo result

# ############################################################################

when isMainModule:
  main()
