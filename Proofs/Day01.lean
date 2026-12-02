import Aoc.Day01
import Init.Data.List.Sort.Lemmas
import Init.Data.List.Nat.Pairwise

namespace Proofs.Day01

open Aoc.Day01

-- Correctness of the solver, independent of text parsing.

private def frequency (ids : Array Id) (id : Id) : Nat :=
  ids.toList.count id

private theorem histogram_fold_get (xs : List Id) (bins : Counts) (id : Id) :
    (xs.foldl (fun bins x => bins.set x.val (bins.get x + 1) x.isLt) bins).get id =
      bins.get id + xs.count id := by
  induction xs generalizing bins with
  | nil => simp
  | cons x xs ih =>
    rw [List.foldl_cons, ih]
    change (bins.set x.val (bins.get x + 1) x.isLt)[id.val] + xs.count id =
      bins.get id + (x :: xs).count id
    rw [Vector.getElem_set]
    by_cases h : x = id
    · subst x
      simp
      omega
    · have hval : x.val ≠ id.val := fun e => h (Fin.ext e)
      simp only [hval, ite_false, List.count_cons_of_ne h]
      rfl

/-- Each histogram bin counts actual occurrences in the input array. -/
theorem histogram_get (ids : Array Id) (id : Id) :
    (histogram ids).get id = ids.toList.count id := by
  unfold histogram
  rw [← Array.foldl_toList, histogram_fold_get]
  change (Vector.replicate 2048 0)[id.val] + ids.toList.count id = _
  simp

private theorem ordered_pairwise (least : Bool) (count : Id → Nat) :
    (ordered least count).Pairwise (preferred least count) := by
  have h := List.pairwise_mergeSort
    (le := fun a b => decide (preferred least count a b))
    (by
      intro a b c
      simp only [decide_eq_true_eq]
      cases least <;> simp [preferred] <;> omega)
    (by
      intro a b
      simp only [Bool.or_eq_true, decide_eq_true_eq]
      cases least <;> simp [preferred] <;> omega)
    (occupied count)
  simpa only [ordered, decide_eq_true_eq] using h

private theorem mem_ordered (least : Bool) (ids : Array Id) (id : Id) :
    id ∈ ordered least (frequency ids) ↔ id ∈ ids.toList := by
  simp [ordered, occupied, List.mem_finRange, frequency]

private theorem ordered_nodup (least : Bool) (count : Id → Nat) :
    (ordered least count).Nodup :=
  (List.mergeSort_perm _ _).symm.nodup ((List.nodup_finRange _).filter _)

private def pickedIds : Picks → List Id
  | (a, b, c) => [a, b, c]

/-- Three distinct IDs that occur in the input, ordered by the requested frequency
    and preferred to every unchosen ID that occurs. -/
def ValidPicks (least : Bool) (ids : Array Id) (p : Picks) : Prop :=
  (pickedIds p).Nodup ∧
  (∀ a ∈ (pickedIds p), a ∈ ids.toList) ∧
  (pickedIds p).Pairwise (preferred least (frequency ids)) ∧
  ∀ a ∈ (pickedIds p), ∀ b ∈ ids.toList, b ∉ (pickedIds p) → preferred least (frequency ids) a b

/-- The input contains at least three distinct IDs, regardless of frequency. -/
def HasThreeIds (ids : Array Id) : Prop :=
  ∃ p : Picks, (pickedIds p).Nodup ∧ ∀ a ∈ (pickedIds p), a ∈ ids.toList

private theorem picks_eq_some_of_length (xs : List Id) (h : 3 ≤ xs.length) :
    ∃ p, picks xs = some p := by
  match xs with
  | a :: b :: c :: _ => exact ⟨(a, b, c), rfl⟩
  | [] | [_] | [_, _] => simp at h

private theorem ordered_picks_valid (least : Bool) (ids : Array Id) (p : Picks)
    (h : picks (ordered least (frequency ids)) = some p) : ValidPicks least ids p := by
  have hn := ordered_nodup least (frequency ids)
  have hs := ordered_pairwise least (frequency ids)
  generalize he : ordered least (frequency ids) = xs at h hn hs
  match xs with
  | [] | [_] | [_, _] => simp [picks] at h
  | a :: b :: c :: rest =>
    simp only [picks, Option.some.injEq] at h
    subst p
    have splitList : a :: b :: c :: rest = [a, b, c] ++ rest := rfl
    rw [splitList, List.nodup_append] at hn
    rw [splitList, List.pairwise_append] at hs
    refine ⟨hn.1, ?_, hs.1, ?_⟩
    · intro x hx
      exact (mem_ordered least ids x).mp (he ▸ (splitList ▸ List.mem_append_left _ hx))
    · intro x hx y hy hyNot
      have hySorted := (mem_ordered least ids y).mpr hy
      rw [he, splitList, List.mem_append] at hySorted
      exact hs.2.2 x hx y (hySorted.resolve_left hyNot)

private theorem ordered_length (least : Bool) (ids : Array Id) (h : HasThreeIds ids) :
    3 ≤ (ordered least (frequency ids)).length := by
  obtain ⟨p, hn, hm⟩ := h
  have hlen : (pickedIds p).length = 3 := by rcases p with ⟨a, b, c⟩; rfl
  rw [← hlen]
  exact hn.length_le_of_subset (fun x hx => (mem_ordered least ids x).mpr (hm x hx))

/-- Whenever the parsed solver returns an answer, its two factors-of-three choices
    are valid and the answers are their products. -/
theorem solveIds_valid (ids : Array Id) (answers : Nat × Nat)
    (h : solveIds ids = some answers) :
    ∃ most least, ValidPicks false ids most ∧ ValidPicks true ids least ∧
      answers = (product most, product least) := by
  have hf : (histogram ids).get = frequency ids := funext (histogram_get ids)
  simp only [solveIds, rank, hf] at h
  cases hm : picks (ordered false (frequency ids)) with
  | none => simp [hm, Option.bind] at h
  | some most =>
    cases hl : picks (ordered true (frequency ids)) with
    | none => simp [hm, hl, Option.bind] at h
    | some least =>
      refine ⟨most, least, ordered_picks_valid false ids most hm,
        ordered_picks_valid true ids least hl, ?_⟩
      simpa [hm, hl, Option.bind, eq_comm] using h

/-- The parsed solver rejects exactly the inputs with fewer than three distinct IDs. -/
theorem solveIds_none_iff (ids : Array Id) : solveIds ids = none ↔ ¬ HasThreeIds ids := by
  constructor
  · intro hn h
    obtain ⟨most, hm⟩ := picks_eq_some_of_length _ (ordered_length false ids h)
    obtain ⟨least, hl⟩ := picks_eq_some_of_length _ (ordered_length true ids h)
    have hf : (histogram ids).get = frequency ids := funext (histogram_get ids)
    simp [solveIds, rank, hf, hm, hl, Option.bind] at hn
  · intro h
    cases he : solveIds ids with
    | none => rfl
    | some answers =>
      obtain ⟨most, _, hm, _, _⟩ := solveIds_valid ids answers he
      exact (h ⟨most, hm.1, hm.2.1⟩).elim

end Proofs.Day01
