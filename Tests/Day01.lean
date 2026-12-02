import Aoc.Day01

namespace Tests.Day01

open Aoc.Day01

private def sample :=
  "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n"

private def sampleIds : Array Id :=
  #[57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]

example : (solve sample).toOption = some (186276, 193050) := by decide +native

/-- Independent check against the original input, not the solver's histogram. -/
private def satisfiesSpec (least : Bool) (ids : Array Id) (chosen : Picks) : Bool :=
  let (a, b, c) := chosen
  let count (id : Nat) := ids.foldl (fun n x => if x.val == id then n + 1 else n) 0
  let x := count a
  let y := count b
  let z := count c
  let cutoff := if least then max x (max y z) else min x (min y z)
  a != b && b != c && a != c && x > 0 && y > 0 && z > 0 && ids.all fun id =>
    let n := id.val
    n == a || n == b || n == c || (if least then count n ≥ cutoff else count n ≤ cutoff)

private def check [BEq α] [Repr α] (label : String) (actual expected : α) : IO Unit := do
  unless actual == expected do
    throw <| IO.userError s!"{label}: expected {repr expected}, got {repr actual}"

private instance [BEq α] : BEq (Except String α) where
  beq
    | .ok a, .ok b => a == b
    | .error a, .error b => a == b
    | _, _ => false

def run : IO Unit := do
  check "Sample parsing" (parse sample) (.ok sampleIds)
  check "CRLF input" (parse "0\r\n100\r\n1023\r\n") (.ok #[0, 100, 1023])
  let badLine := .error "Line 2: expected one ID from 0 to 1023."
  check "Non-numeric input" (parse "57\nnot a number\n") badLine
  check "Out of range" (parse "57\n1024\n") badLine
  check "Internal blank line" (parse "57\n\n1\n") badLine
  check "Empty input" (solve "") (.error "Expected at least three distinct IDs.")
  check "Too few distinct IDs" (solve "1\n2\n2\n1\n") (.error "Expected at least three distinct IDs.")

  let bins := histogram sampleIds
  check "Occupied bins" (bins.zipIdx.toList.filter (·.1 != 0))
    [(5, 43), (2, 45), (1, 55), (6, 57), (4, 76), (3, 78)]
  let some (most, least) := rank bins | throw <| IO.userError "Could not rank the sample."
  check "Most frequent picks" most (57, 43, 76)
  check "Least frequent picks" least (55, 45, 78)
  check "Most frequent specification" (satisfiesSpec false sampleIds most) true
  check "Least frequent specification" (satisfiesSpec true sampleIds least) true
  check "Specification rejects worse picks" (satisfiesSpec false sampleIds (57, 43, 78)) false
  check "Sample answers" (solve sample) (.ok (186276, 193050))

  let tiedIds := (Array.range 40).reverse.map fun n => Fin.ofNat 1024 (n + 1)
  check "Ties prefer lower IDs" (rank (histogram tiedIds)) (some ((1, 2, 3), (1, 2, 3)))
  let largeInput := String.join (List.replicate 9000 "1\n") ++ "2\n1023\n"
  check "Input larger than 16 KiB" (solve largeInput) (.ok (2046, 2046))
  IO.println "Day 01 tests passed."

end Tests.Day01
