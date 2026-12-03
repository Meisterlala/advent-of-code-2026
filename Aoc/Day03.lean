namespace Aoc.Day03

def Char.isTree (c : Char) : Bool :=
  c == '#'

def parse (input : String) : Array (Array Bool) :=
  let lines := input.lines.toStringArray
  let chars := lines.map String.toList
  -- Check for rectangular
  let rectangular :=
    match chars[0]? with
    | none => true
    | some first => chars.all (fun row => row.length == first.length)
  assert! rectangular
  chars.map (fun row => (row.map Char.isTree).toArray)

def solve (_input : String) : Nat × Nat :=
  (0, 0)

end Aoc.Day03
