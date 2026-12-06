#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

discard """
  Not an optimal solution:

  $ time ./part1.nim
  1.18 secs

  This is a debug build, but still. It could be optimized,
  it should be much faster.
"""

import std/strutils # strip, split, join
import std/strformat # &"Hello {name}!"
import std/sequtils # toSeq(iter), map, filter
import std/math # sum
import std/tables
import std/sets

proc input(prompt: string = ""): string =
  stdout.write(prompt)
  stdin.readLine()

# ⌜Start: Node ##############################################################
type Node = ref object
  i, j: int
  fixed_value: int = -1
  options: HashSet[int]
  closed: bool = false

proc `$`(n: Node): string =
  if n.isNil:
    "nil"
  else:
    $n[]

# ⌞End: Node ################################################################

let dummyNode = Node(i: -1, j: -1) # dummy value if the given node was not found

# ⌜Start: Grid ##############################################################
type Grid = object
  d: Table[int, seq[int]]
  closed_nodes: seq[Node]
  open_nodes: seq[Node]
  size: int # the grid's dimension is size x size
  lastIndex: int
  lookupTable: Table[(int, int), Node]

proc getNumberOfConnections(node: Node, lastIndex: int): int =
  let (i, j) = (node.i, node.j)
  if (i == 0 and j == 0) or (i == 0 and j == lastIndex) or (i == lastIndex and j == 0) or
      (i == lastIndex and j == lastIndex):
    return 2
  # else:
  if i == 0 or i == lastIndex or j == 0 or j == lastIndex:
    return 3
  # else:
  return 4

proc newGrid(fname: string): Grid =
  let lines = readFile(fname).strip.splitLines.filterIt(not it.startsWith('#'))
  for line in lines:
    let
      parts = line.split("-")
      left = parts[0].parseInt
      rightSide = parts[1].split(",").map(parseInt)
    #
    for right in rightSide:
      if left notin result.d:
        result.d[left] = @[]
      result.d[left].addUnique(right)
      if right notin result.d:
        result.d[right] = @[]
      result.d[right].addUnique(left)
    #
  #
  result.size = sqrt(result.d.len.float).int
  result.lastIndex = result.size - 1
  #
  for i in 0 .. result.lastIndex:
    for j in 0 .. result.lastIndex:
      var node = Node(i: i, j: j)
      result.lookupTable[(i, j)] = node
      let numberOfConnections = getNumberOfConnections(node, result.lastIndex)
      for k, v in result.d.pairs:
        if v.len == numberOfConnections:
          node.options.incl(k)
        #
      #
      result.open_nodes.add(node)
  #
  result

proc getNodeAt(self: Grid, i, j: int): Node =
  self.lookupTable.getOrDefault((i, j), dummyNode)

proc debug(self: Grid) =
  for k, v in self.d.pairs:
    echo &"{k}: {v}"
  #
  echo &"Size: {self.size} x {self.size}"

proc show(self: Grid) =
  for i in 0 .. self.lastIndex:
    for j in 0 .. self.lastIndex:
      let node = self.getNodeAt(i, j)
      if j > 0:
        stdout.write("---")
      stdout.write(node[])
    #
    echo ""

proc getNeighborsOf(self: Grid, curr: Node): seq[Node] =
  let
    (i, j) = (curr.i, curr.j)
    others = @[
      self.getNodeAt(i - 1, j),
      self.getNodeAt(i + 1, j),
      self.getNodeAt(i, j - 1),
      self.getNodeAt(i, j + 1),
    ]
  #
  others.filterIt(it.i >= 0) # exclude dummy nodes

proc update_neighbors(self: var Grid, curr: Node) =
  var others = self.getNeighborsOf(curr)
  let set1 = self.d[curr.fixed_value].toHashSet
  for other in others:
    other.options = other.options.intersection(set1)

proc draw_grid(self: Grid) =
  for i in 0 .. self.lastIndex:
    for j in 0 .. self.lastIndex:
      let node = self.getNodeAt(i, j)
      if j > 0:
        stdout.write "    "
      stdout.write &"({node.fixed_value})"
    #
    echo ""

proc start(self: var Grid) =
  while self.open_nodes.len > 0:
    # Whose options set is the smallest?
    var idx = 0
    for i in 1 ..< self.open_nodes.len:
      let curr_length = self.open_nodes[i].options.len
      if curr_length < self.open_nodes[idx].options.len:
        idx = i
        if curr_length == 1:
          break
        #
      #
    #
    var first = self.open_nodes[idx]
    self.open_nodes.delete(idx)
    assert first.options.len > 0
    let selected_option = first.options.toSeq[0]
    first.fixed_value = selected_option
    first.closed = true
    self.closed_nodes.add(first)
    for other in self.open_nodes:
      other.options.excl(selected_option)
    #
    self.update_neighbors(first)
    # self.draw_grid()
    # discard input("Press ENTER...")

proc print_result(self: Grid) =
  if self.size mod 2 == 0:
    echo &"The grid is {self.size} x {self.size}; there's no middle node"
    return
  # else:
  let
    middle = self.size div 2
    node = self.getNodeAt(middle, middle)
  #
  echo node.fixed_value

# ⌞End: Grid ################################################################

proc main() =
  # let fname = "example2.txt" # own example
  # let fname = "example1.txt"
  let fname = "input.txt"

  var g = newGrid(fname)
  # g.debug()
  # g.show()
  g.start()
  g.print_result()

# ############################################################################

when isMainModule:
  main()
