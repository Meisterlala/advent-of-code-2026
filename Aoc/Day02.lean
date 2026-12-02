namespace Aoc.Day02

inductive Color where
  | red : Color
  | orange : Color
  | yellow : Color
  | green : Color
  | blue : Color
  | violet : Color
  deriving Repr, BEq

def Color.fromChar (c : Char) : Option Color :=
  match c with
  | 'r' => some Color.red
  | 'o' => some Color.orange
  | 'y' => some Color.yellow
  | 'g' => some Color.green
  | 'b' => some Color.blue
  | 'v' => some Color.violet
  | _ => none

def Color.number (c : Color) : Nat :=
  match c with
  | Color.red => 0
  | Color.orange => 1
  | Color.yellow => 2
  | Color.green => 3
  | Color.blue => 4
  | Color.violet => 5

def distance (a b : Color) : Nat :=
  let n_a := Color.number a
  let n_b := Color.number b
  if n_a < n_b then n_b - n_a else (n_b + 6) - n_a

def distances (colors : List Color) : List Nat :=
  let second_element := colors.tail
  let pairs := colors.zip second_element
  pairs.map (Function.uncurry distance)

def parse (input : String) : List Color :=
  input.toList.filterMap Color.fromChar

def solvePart1 (input : String) : Nat :=
  let colors := parse input
  let dists := distances (Color.red :: colors)
  dists.sum

def solve (input : String) : Nat × Nat :=
  (solvePart1 input, 0) -- Part 2 is not implemented yet.

end Aoc.Day02
