import Aoc.Day01
import Aoc.Input

namespace Aoc

abbrev Solver := String → Except String (Nat × Nat)

/-- Implemented days, in the order they run when no day is given. -/
private def solutions : List (Nat × Solver) := [(1, Day01.solve)]

private def dayNumber (arg : String) : IO Nat := do
  match arg.toNat? with
  | some day =>
    if 1 ≤ day && day ≤ 25 then return day
    throw <| IO.userError "Expected a day from 1 to 25."
  | none => throw <| IO.userError "Expected a day from 1 to 25."

private def solverFor (day : Nat) : IO Solver := do
  match solutions.lookup day with
  | some solve => return solve
  | none => throw <| IO.userError s!"Day {Input.dayDigits day} is not implemented."

private def runSolver (day : Nat) (solve : Solver) (text : String) : IO (Nat × Nat) := do
  match solve text with
  | .ok answers => return answers
  | .error msg => throw <| IO.userError s!"Day {Input.dayDigits day}: {msg}"

private def runDay (day : Nat) (solve : Solver) : IO Unit := do
  let label := s!"Day {Input.dayDigits day}"
  let text ← try Input.read day catch e => throw <| IO.userError s!"{label}: {e}"
  let (part1, part2) ← runSolver day solve text
  IO.println s!"{label} | Part 1 | {part1}"
  IO.println s!"{label} | Part 2 | {part2}"

private def runAll : IO UInt32 := do
  let mut failed := false
  for (day, solve) in solutions do
    try
      runDay day solve
    catch e =>
      IO.eprintln e.toString
      failed := true
  return if failed then 1 else 0

-- Keep an explicit call per sample even when the solver and input are unchanged.
@[noinline] private def timed (day : Nat) (solve : Solver) (text : String) :
    IO ((Nat × Nat) × Nat) := do
  let start ← IO.monoNanosNow
  let answers ← runSolver day solve text
  let finish ← IO.monoNanosNow
  return (answers, finish - start)

private def benchmark (day runs : Nat) : IO Unit := do
  let solve ← solverFor day
  let text ← Input.read day (allowDownload := false)
  let (expected, _) ← timed day solve text -- Warm up before measuring.
  let mut samples := #[]
  for _ in [:runs] do
    let (answers, elapsed) ← timed day solve text
    unless answers == expected do
      throw <| IO.userError "Answers changed between benchmark runs."
    samples := samples.push elapsed
  let sorted := samples.qsort (· < ·)
  let median := (sorted[(runs - 1) / 2]! + sorted[runs / 2]!) / 2
  IO.println s!"Day {Input.dayDigits day}: median {median} ns ({runs} runs, parsing and solving)"

private def usage := "Usage: aoc2026 [DAY]\n       aoc2026 bench DAY [RUNS]"

private def run (args : List String) : IO UInt32 := do
  if args.isEmpty then return ← runAll
  match args with
  | ["-h"] | ["--help"] => IO.println usage
  | ["bench", arg] => do benchmark (← dayNumber arg) 10
  | ["bench", arg, count] => do
    let some (runs + 1) := count.toNat? | throw <| IO.userError "RUNS must be a positive integer."
    benchmark (← dayNumber arg) (runs + 1)
  | ["bench"] => throw <| IO.userError usage
  | [arg] => do
    let day ← dayNumber arg
    runDay day (← solverFor day)
  | _ => throw <| IO.userError usage
  return 0

end Aoc

def main (args : List String) : IO UInt32 := do
  try
    Aoc.run args
  catch e =>
    IO.eprintln e.toString
    return 1
