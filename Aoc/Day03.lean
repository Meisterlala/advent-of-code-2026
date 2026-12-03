namespace Aoc.Day03

abbrev Grid :=
  Array (Array Bool)

structure Square where
  row : Nat
  col : Nat
  side : Nat

def Char.isTree (c : Char) : Bool :=
  c == '#'

def parse (input : String) : Grid :=
  let lines := input.lines.toStringArray
  let chars := lines.map String.toList
  -- Check for rectangular
  let rectangular :=
    match chars[0]? with
    | none => true
    | some first => chars.all (fun row => row.length == first.length)
  assert! rectangular
  chars.map (fun row => (row.map Char.isTree).toArray)

def hasTree (grid : Grid) (row col : Nat) : Bool :=
  (grid[row]?.bind (fun cells => cells[col]?)).getD false

def isAxisAlignedSquare (grid : Grid) (row col side : Nat) : Bool :=
  side > 0 && hasTree grid row col && hasTree grid row (col + side) &&
    hasTree grid (row + side) col && hasTree grid (row + side) (col + side)

def axisAlignedSquares (grid : Grid) : List Square := Id.run do
  let mut squares : List Square := []
  for row in [0:grid.size] do
    let cells := grid[row]!
    for col in [0:cells.size] do
      if cells[col]! then
        -- The range excludes the first side length that runs off either edge.
        for side in [1:min (grid.size - row) (cells.size - col)] do
          if isAxisAlignedSquare grid row col side then
            squares := { row, col, side } :: squares
  return squares.reverse

def hasTreeAt (grid : Grid) (row col : Int) : Bool :=
  row >= 0 && col >= 0 && hasTree grid row.toNat col.toNat

-- The first two corners are already known trees. Turn (dr, dc) into (dc, -dr).
def completesSquare (grid : Grid) (a b : Int × Int) : Bool :=
  let dr := b.1 - a.1
  let dc := b.2 - a.2
  hasTreeAt grid (a.1 + dc) (a.2 - dr) &&
    hasTreeAt grid (b.1 + dc) (b.2 - dr)

def treePositions (grid : Grid) : Array (Int × Int) := Id.run do
  let mut trees : Array (Int × Int) := #[]
  for r in [0:grid.size] do
    let row := grid[r]!
    for c in [0:row.size] do
      if row[c]! then
        trees := trees.push (Int.ofNat r, Int.ofNat c)
  return trees

def countAllSquares (grid : Grid) : Nat := Id.run do
  let trees := treePositions grid
  let mut count := 0
  for a in trees do
    for b in trees do
      -- Exactly one clockwise side goes right and either down or level.
      if b.1 >= a.1 && b.2 > a.2 && completesSquare grid a b then
        count := count + 1
  return count

def solve (input : String) : Nat × Nat :=
  let grid := parse input
  ((axisAlignedSquares grid).length, countAllSquares grid)

end Aoc.Day03
