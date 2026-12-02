namespace Aoc.Day01

abbrev Id := Fin 1024
abbrev Counts := Vector Nat 1024
abbrev Row := Nat × Nat
abbrev Picks := Nat × Nat × Nat

def parse (text : String) : Except String (Array Id) := do
  let text := (text.replace "\r\n" "\n").trimAsciiEnd.toString
  if text.isEmpty then return #[]
  let mut ids := #[]
  for (line, i) in (text.splitOn "\n").zipIdx do
    let error := s!"Line {i + 1}: expected one ID from 0 to 1023."
    let some n := line.toNat? | throw error
    if h : n < 1024 then
      ids := ids.push ⟨n, h⟩
    else
      throw error
  return ids

def histogram (ids : Array Id) : Counts :=
  ids.foldl (fun bins id => bins.set id.val (bins.get id + 1) id.isLt) (Vector.replicate 1024 0)

/-- Insert a candidate, keeping at most `slots` entries. Bins are visited in ascending
ID order, so an existing candidate wins a frequency tie. -/
private def insertRanked (better : Nat → Nat → Bool) (row : Row) :
    Nat → List Row → List Row
  | 0, _ => []
  | _ + 1, [] => [row]
  | slots + 1, head :: tail =>
    if better row.2 head.2 then row :: (head :: tail).take slots
    else head :: insertRanked better row slots tail

private def picks : List Row → Option Picks
  | (a, _) :: (b, _) :: (c, _) :: _ => some (a, b, c)
  | _ => none

/-- Rank only occupied bins, tracking both sets of winners in one pass. -/
def rank (bins : Counts) : Option (Picks × Picks) := do
  let mut most := []
  let mut least := []
  for (count, id) in bins.zipIdx do
    if count != 0 then
      most := insertRanked (· > ·) (id, count) 3 most
      least := insertRanked (· < ·) (id, count) 3 least
  return (← picks most, ← picks least)

def product (p : Picks) : Nat :=
  let (a, b, c) := p
  a * b * c

def solve (text : String) : Except String (Nat × Nat) := do
  let ids ← parse text
  let some (most, least) := rank (histogram ids)
    | throw "Expected at least three distinct IDs."
  return (product most, product least)

end Aoc.Day01
