namespace Aoc.Day01

abbrev Id :=
  Fin 2048

abbrev Counts :=
  Vector Nat 2048

abbrev Picks :=
  Id × Id × Id

def parse (text : String) : Except String (Array Id) := do
  let text := (text.replace "\r\n" "\n").trimAsciiEnd.toString
  if text.isEmpty then
    return #[]
  let mut ids := #[]
  for (line, i) in (text.splitOn "\n").zipIdx do
    let error := s!"Line {i + 1}: expected one ID from 0 to 2047."
    let some n := line.toNat? | throw error
    if h : n < 2048 then
      ids := ids.push ⟨n, h⟩
    else
      throw error
  return ids

def histogram (ids : Array Id) : Counts :=
  ids.foldl (fun bins id => bins.set id.val (bins.get id + 1) id.isLt) (Vector.replicate 2048 0)

def picks : List Id → Option Picks
  | a :: b :: c :: _ => some (a, b, c)
  | _ => none

/-- Better frequency first, with lower IDs first on ties. `least` reverses only
    the frequency comparison. -/
def preferred (least : Bool) (count : Id → Nat) (a b : Id) : Prop :=
  (if least then count a < count b else count b < count a) ∨ (count a = count b ∧ a.val ≤ b.val)

instance (least : Bool) (count : Id → Nat) (a b : Id) : Decidable (preferred least count a b) := by
  cases least <;> unfold preferred <;> dsimp <;> infer_instance

def occupied (count : Id → Nat) : List Id :=
  (List.finRange 2048).filter (fun id => 0 < count id)

def ordered (least : Bool) (count : Id → Nat) : List Id :=
  (occupied count).mergeSort (fun a b => decide (preferred least count a b))

/-- Rank only IDs with a nonzero frequency. -/
def rank (bins : Counts) : Option (Picks × Picks) := do
  let most ← picks (ordered false bins.get)
  let least ← picks (ordered true bins.get)
  return (most, least)

def product (p : Picks) : Nat :=
  let (a, b, c) := p
  a.val * b.val * c.val

/-- The solver on already-parsed IDs. -/
def solveIds (ids : Array Id) : Option (Nat × Nat) :=
  (rank (histogram ids)).map fun (most, least) => (product most, product least)

def solve (text : String) : Nat × Nat :=
  match parse text with
  | .error message => panic! message
  | .ok ids =>
    match solveIds ids with
    | some result => result
    | none => panic! "Expected at least three distinct IDs."

end Aoc.Day01
