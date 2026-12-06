#!/usr/bin/env nimbang
#off:nimbang-args c -d:release
#nimbang-settings hideDebugInfo

discard """
  I got fed up with this exercise, so I printed the grid, opened it in VS Code,
  made the font size smaller, located node 2026 with my eyes, and investigated
  its distance from a fix point (1, 2 or 3).
  Special nodes are indicated netween square brackets: [...]
  The coordinates of node 2026 were figured out like this.

  $ ./part2.nim >out_input.txt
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

type Point = object
  x, y: int # coordinates

# ⌜Start: Node ##############################################################
type Node = ref object
  i, j: int
  coordinates: Point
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
  fname: string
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
  result.fname = fname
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

proc getNode(self: Grid, value: int): Node =
  for node in self.closed_nodes & self.open_nodes:
    if node.fixed_value == value:
      return node
    #
  #
  dummyNode # if not found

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
  let special = [1, 2, 3, 2026]
  for i in 0 .. self.lastIndex:
    for j in 0 .. self.lastIndex:
      let node = self.getNodeAt(i, j)
      if j > 0:
        stdout.write ""
      stdout.write(
        if node.fixed_value in special:
          "[$1 (i:$2,j:$3,x:$4,y:$5)]".format(
            node.fixed_value, node.i, node.j, node.coordinates.x, node.coordinates.y
          )
        else:
          &"({node.fixed_value:4})"
      )
    #
    echo ""

proc getIndexOf(self: Grid, node: Node): int =
  for i in 0 .. self.lastIndex:
    if self.open_nodes[i].fixed_value == node.fixed_value:
      return i

proc start(self: var Grid) =
  # Initialization:
  var fixPoints: Table[int, Point]
  if self.fname == "example1.txt":
    fixPoints =
      {1: Point(x: 11, y: 20), 2: Point(x: 10, y: 22), 3: Point(x: 12, y: 20)}.toTable
  #
  if self.fname == "input.txt":
    fixPoints =
      {1: Point(x: 47, y: 30), 2: Point(x: 29, y: 59), 3: Point(x: 56, y: 35)}.toTable
  #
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
    if first.fixed_value in fixPoints:
      first.coordinates = fixPoints[first.fixed_value]
    first.closed = true
    self.closed_nodes.add(first)
    for other in self.open_nodes:
      other.options.excl(selected_option)
    #
    self.update_neighbors(first)
    # self.draw_grid()
    # discard input("Press ENTER...")
  #
  # self.draw_grid()
  # if self.fname == "example1.txt":
  # echo self.getNode(1)
  # echo self.getNode(2)
  # echo self.getNode(3)
  # echo self.getNode(7)
  #
  self.draw_grid()

# ⌞End: Grid ################################################################

proc main() =
  # let fname = "example2.txt" # own example
  # let fname = "example1.txt"
  let fname = "input.txt"

  var g = newGrid(fname)
  # g.debug()
  # g.show()
  g.start()

# ############################################################################

when isMainModule:
  main()
