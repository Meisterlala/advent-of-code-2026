import Aoc.Day02
import Init.Data.List.Perm

namespace Proofs.Day02

open Aoc.Day02

private instance : LawfulBEq Color where
  eq_of_beq {a b} h := by cases a <;> cases b <;> first | rfl | contradiction
  rfl {a} := by cases a <;> decide

/-- A legal move follows the six-color cycle and travels at least one step. -/
def MoveDistance (start target : Color) (n : Nat) : Prop :=
  0 < n ∧ n ≤ 6 ∧ (start.number + n) % 6 = target.number

/-- `distance` returns the unique legal forward distance. -/
theorem distance_correct (start target : Color) (n : Nat) :
    MoveDistance start target n ↔ n = distance start target := by
  have hd : MoveDistance start target (distance start target) := by
    unfold MoveDistance
    cases start <;> cases target <;> decide
  constructor
  · intro hn
    unfold MoveDistance at hd hn
    omega
  · intro h
    rw [h]
    exact hd

/-- The travel total for following the given instructions from a starting color. -/
inductive Travels : Color → List Color → Nat → Prop where
  | nil (current : Color) : Travels current [] 0
  | cons {current next : Color} {rest : List Color} {step total : Nat}
      (move : MoveDistance current next step) (tail : Travels next rest total) :
      Travels current (next :: rest) (step + total)

private theorem distances_correct (current : Color) (colors : List Color) :
    Travels current colors (distances (current :: colors)).sum := by
  induction colors generalizing current with
  | nil => exact .nil current
  | cons next rest ih =>
    exact .cons ((distance_correct current next _).mpr rfl) (ih next)

/-- Every instruction travels at least as far as any instruction still available. -/
inductive Greedy : Color → List Color → Prop where
  | nil (current : Color) : Greedy current []
  | cons {current next : Color} {rest : List Color}
      (furthest : ∀ candidate ∈ rest, distance current candidate ≤ distance current next)
      (tail : Greedy next rest) : Greedy current (next :: rest)

private theorem fold_best (current best : Color) (rest : List Color) :
    let winner := rest.foldl (fun best candidate =>
      if distance current candidate > distance current best then candidate else best) best
    winner ∈ best :: rest ∧
      ∀ candidate ∈ best :: rest, distance current candidate ≤ distance current winner := by
  induction rest generalizing best with
  | nil => simp
  | cons color rest ih =>
    simp only [List.foldl_cons]
    split
    · rename_i h
      obtain ⟨hm, hmax⟩ := ih color
      refine ⟨List.mem_cons_of_mem _ hm, ?_⟩
      intro candidate hc
      rcases List.mem_cons.mp hc with he | hc
      · subst candidate
        exact Nat.le_trans (Nat.le_of_lt h) (hmax color List.mem_cons_self)
      · exact hmax candidate hc
    · rename_i h
      obtain ⟨hm, hmax⟩ := ih best
      refine ⟨?_, ?_⟩
      · rcases List.mem_cons.mp hm with he | hm
        · exact List.mem_cons.mpr (Or.inl he)
        · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ hm)
      · intro candidate hc
        rcases List.mem_cons.mp hc with he | hc
        · subst candidate
          exact hmax best List.mem_cons_self
        · rcases List.mem_cons.mp hc with he | hc
          · subst candidate
            exact Nat.le_trans (Nat.le_of_not_gt h) (hmax best List.mem_cons_self)
          · exact hmax candidate (List.mem_cons_of_mem _ hc)

/-- When given enough steps, the rearrangement uses each original instruction
    exactly once and chooses a furthest move at every step. -/
theorem rearrange_correct (steps : Nat) (current : Color) (colors : List Color)
    (enough : colors.length ≤ steps) :
    (rearrange steps current colors).Perm colors ∧ Greedy current (rearrange steps current colors) := by
  induction steps generalizing current colors with
  | zero =>
    cases colors with
    | nil => exact ⟨List.Perm.nil, .nil current⟩
    | cons first rest => simp at enough
  | succ steps ih =>
    cases colors with
    | nil => exact ⟨List.Perm.nil, .nil current⟩
    | cons first rest =>
      let next := rest.foldl (fun best candidate =>
        if distance current candidate > distance current best then candidate else best) first
      obtain ⟨hm, hmax⟩ := fold_best current first rest
      change next ∈ first :: rest at hm
      have hp := List.perm_cons_erase hm
      have hlen : ((first :: rest).erase next).length ≤ steps := by
        rw [List.length_erase_of_mem hm]
        simpa using enough
      obtain ⟨htail, hgreedy⟩ := ih next _ hlen
      change (next :: rearrange steps next ((first :: rest).erase next)).Perm (first :: rest) ∧
        Greedy current (next :: rearrange steps next ((first :: rest).erase next))
      refine ⟨(htail.cons next).trans hp.symm, .cons ?_ hgreedy⟩
      intro candidate hc
      exact hmax candidate (hp.mem_iff.mpr (List.mem_cons_of_mem next (htail.mem_iff.mp hc)))

/-- Both answers follow the puzzle rules for the colors produced by parsing. -/
theorem solve_correct (input : String) :
    Travels Color.red (parse input) (solve input).1 ∧
    ∃ program, program.Perm (parse input) ∧ Greedy Color.red program ∧
      Travels Color.red program (solve input).2 := by
  refine ⟨distances_correct Color.red (parse input), ?_⟩
  let program := rearrange (parse input).length Color.red (parse input)
  obtain ⟨hp, hg⟩ := rearrange_correct (parse input).length Color.red (parse input) (Nat.le_refl _)
  exact ⟨program, hp, hg, distances_correct Color.red program⟩

end Proofs.Day02
