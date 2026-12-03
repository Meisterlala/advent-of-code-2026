import Aoc.Day03
import Init.Data.Range.Lemmas
import Init.Data.List.Nat.Pairwise

namespace Proofs.Day03

open Aoc.Day03

/-- A tree is an in-bounds grid cell whose value is true. -/
def Tree (grid : Grid) (row col : Nat) : Prop :=
  ∃ h : row < grid.size, grid[row][col]? = some true

private theorem tree_iff (grid : Grid) (row col : Nat) :
    hasTree grid row col = true ↔ Tree grid row col := by
  by_cases h : row < grid.size
  · rw [hasTree, getElem?_pos grid row h]
    cases e : (grid[row][col]?) with
    | none => simp [Tree, h, e]
    | some b => cases b <;> simp [Tree, h, e]
  · simp [hasTree, Tree, h]

/-- An axis-aligned square has a positive side and four tree corners. -/
def AxisSquare (grid : Grid) (s : Square) : Prop :=
  0 < s.side ∧ Tree grid s.row s.col ∧ Tree grid s.row (s.col + s.side) ∧
    Tree grid (s.row + s.side) s.col ∧ Tree grid (s.row + s.side) (s.col + s.side)

theorem axisCheck_correct (grid : Grid) (s : Square) :
    isAxisAlignedSquare grid s.row s.col s.side = true ↔ AxisSquare grid s := by
  simp [isAxisAlignedSquare, AxisSquare, tree_iff, and_assoc]

abbrev Point := Int × Int

/-- Interpret a signed coordinate without clamping negative coordinates to zero. -/
def TreeAt (grid : Grid) (p : Point) : Prop :=
  0 ≤ p.1 ∧ 0 ≤ p.2 ∧ Tree grid p.1.toNat p.2.toNat

private theorem treeAt_iff (grid : Grid) (p : Point) :
    hasTreeAt grid p.1 p.2 = true ↔ TreeAt grid p := by
  simp [hasTreeAt, TreeAt, tree_iff, and_assoc]

/-- The vertex opposite the start of a clockwise side from `a` to `b`. -/
def opposite (a b : Point) : Point :=
  (b.1 + (b.2 - a.2), b.2 - (b.1 - a.1))

/-- A clockwise square, specified by its first directed edge. -/
def ClockwiseSquare (grid : Grid) (a b : Point) : Prop :=
  a ≠ b ∧ TreeAt grid a ∧ TreeAt grid b ∧
    TreeAt grid (opposite a b) ∧ TreeAt grid (opposite b (opposite a b))

def Canonical (a b : Point) : Prop := a.1 ≤ b.1 ∧ a.2 < b.2

/-- The four clockwise edges have displacement `(r,c)`, `(c,-r)`,
`(-r,-c)`, and `(-c,r)`. Exactly one goes right without going up. -/
theorem canonicalDirection_unique (r c : Int) (h : r ≠ 0 ∨ c ≠ 0) :
    (if 0 ≤ r ∧ 0 < c then 1 else 0 : Nat) +
    (if 0 ≤ c ∧ 0 < -r then 1 else 0) +
    (if 0 ≤ -r ∧ 0 < -c then 1 else 0) +
    (if 0 ≤ -c ∧ 0 < r then 1 else 0) = 1 := by
  split <;> split <;> split <;> split <;> omega

private theorem opposite_reverse (a b : Point) :
    opposite b (opposite a b) = (a.1 + (b.2 - a.2), a.2 - (b.1 - a.1)) := by
  apply Prod.ext <;> simp [opposite] <;> omega

theorem rotatedCheck_correct (grid : Grid) (a b : Point) (h : Canonical a b)
    (ha : TreeAt grid a) (hb : TreeAt grid b) :
    completesSquare grid a b = true ↔ ClockwiseSquare grid a b := by
  have hn : a ≠ b := by intro e; exact (Int.lt_irrefl _) (e ▸ h.2)
  simp only [ClockwiseSquare, ha, hb, true_and, opposite_reverse, ne_eq, not_false_eq_true,
    show (a = b) = False from propext (iff_false_intro hn)]
  simp [completesSquare, opposite, treeAt_iff grid (_, _), and_comm]

private theorem yield_if (p : Prop) [Decidable p] (x y : α) :
    (if p then (pure (.yield x) : Id (ForInStep α)) else pure (.yield y)) =
      pure (.yield (if p then x else y)) := by split <;> rfl

private def locations (grid : Grid) : List (Nat × Nat) :=
  (List.range' 0 grid.size).flatMap fun r =>
    (List.range' 0 grid[r]!.size).map fun c => (r, c)

private def axisCandidates (grid : Grid) : List Square :=
  (locations grid).flatMap fun (r, c) =>
    if grid[r]![c]! then
      ((List.range' 1 (min (grid.size - r) (grid[r]!.size - c) - 1)).filter
        (isAxisAlignedSquare grid r c)).map fun side => { row := r, col := c, side }
    else []

private theorem foldl_ite_nil (p : Prop) [Decidable p] (xs : List α) (f : β → α → β) (z : β) :
    (if p then xs else []).foldl f z = if p then xs.foldl f z else z := by
  split <;> rfl

private theorem axis_eq_candidates (grid : Grid) : axisAlignedSquares grid = axisCandidates grid := by
  have rev (xs : List Square) : xs.reverse = xs.foldl (fun acc x => x :: acc) [] := by
    simp
  rw [← List.reverse_reverse (axisCandidates grid), rev (axisCandidates grid)]
  simp [axisAlignedSquares, axisCandidates, locations, yield_if, List.foldl_flatMap, List.foldl_map,
    List.foldl_filter, foldl_ite_nil]

private def listedTrees (grid : Grid) : List Point :=
  ((locations grid).filter fun (r, c) => grid[r]![c]!).map fun (r, c) => (Int.ofNat r, Int.ofNat c)

private theorem toList_fold_push (xs : List α) (p : α → Bool) (f : α → β) (acc : Array β) :
    (xs.foldl (fun a x => if p x then a.push (f x) else a) acc).toList =
      acc.toList ++ (xs.filter p).map f := by
  induction xs generalizing acc with
  | nil => simp
  | cons x xs ih => by_cases h : p x = true <;> simp [h, ih, List.append_assoc]

private theorem trees_eq_list (grid : Grid) : (treePositions grid).toList = listedTrees grid := by
  rw [← List.nil_append (listedTrees grid)]
  change _ = (#[] : Array Point).toList ++ _
  unfold listedTrees
  rw [← toList_fold_push]
  simp [treePositions, locations, yield_if, List.foldl_flatMap, List.foldl_map]

private def squarePairs (grid : Grid) : List (Point × Point) :=
  (listedTrees grid).flatMap fun a => (listedTrees grid).map fun b => (a, b)

private def accepted (grid : Grid) (ab : Point × Point) : Bool :=
  (ab.1.1 ≤ ab.2.1 && ab.1.2 < ab.2.2) && completesSquare grid ab.1 ab.2

/-- The canonical directed edges of all squares in the tree grid. -/
def rotatedSquares (grid : Grid) : List (Point × Point) :=
  (squarePairs grid).filter (accepted grid)

private theorem foldl_count (xs : List α) (p : α → Bool) (n : Nat) :
    xs.foldl (fun a x => if p x then a + 1 else a) n = n + (xs.filter p).length := by
  induction xs generalizing n with
  | nil => simp
  | cons x xs ih => by_cases h : p x = true <;> simp [h, ih] <;> omega

private theorem count_eq_length (grid : Grid) : countAllSquares grid = (rotatedSquares grid).length := by
  rw [← Nat.zero_add (rotatedSquares grid).length]
  unfold rotatedSquares
  rw [← foldl_count]
  simp [countAllSquares, yield_if, ← Array.forIn_toList, trees_eq_list, squarePairs, accepted,
    List.foldl_flatMap, List.foldl_map]

private theorem nodup_map_of_injective (xs : List α) (f : α → β)
    (hi : ∀ a b, f a = f b → a = b) (hs : xs.Nodup) : (xs.map f).Nodup := by
  apply List.pairwise_map.mpr
  exact hs.imp (fun h e => h (hi _ _ e))

private theorem nodup_grouped (xs : List α) (group : α → List β) (key : β → α)
    (hs : xs.Nodup) (hg : ∀ a, (group a).Nodup)
    (hk : ∀ a x, x ∈ group a → key x = a) : (xs.flatMap group).Nodup := by
  apply List.pairwise_flatMap.mpr
  refine ⟨fun a _ => hg a, hs.imp ?_⟩
  intro a b hab x hx y hy e
  subst y
  exact hab ((hk _ _ hx).symm.trans (hk _ _ hy))

private theorem locations_nodup (grid : Grid) : (locations grid).Nodup := by
  apply nodup_grouped _ _ Prod.fst (List.nodup_range' 1)
  · intro r
    exact nodup_map_of_injective _ _ (fun _ _ h => congrArg Prod.snd h) (List.nodup_range' 1)
  · intro r p hp
    obtain ⟨c, _, rfl⟩ := List.mem_map.mp hp
    rfl

private theorem mem_locations (grid : Grid) (r c : Nat) :
    (r, c) ∈ locations grid ↔ r < grid.size ∧ c < grid[r]!.size := by
  simp [locations]

private theorem tree_iff_bounds (grid : Grid) (r c : Nat) :
    Tree grid r c ↔ r < grid.size ∧ c < grid[r]!.size ∧ grid[r]![c]! = true := by
  by_cases hr : r < grid.size
  · by_cases hc : c < grid[r]!.size
    · have h : c < grid[r].size := by simpa [getElem!_pos grid r hr] using hc
      simp [Tree, hr, h]
    · have h : ¬ c < grid[r].size := by simpa [getElem!_pos grid r hr] using hc
      simp [Tree, hr, h]
  · simp [Tree, hr]

/-- The list for Part 1 contains precisely the valid axis-aligned squares. -/
theorem axisAlignedSquares_mem (grid : Grid) (s : Square) :
    s ∈ axisAlignedSquares grid ↔ AxisSquare grid s := by
  rw [axis_eq_candidates]
  rcases s with ⟨r, c, side⟩
  simp only [axisCandidates, List.mem_flatMap, Prod.exists, mem_locations]
  constructor
  · rintro ⟨r', c', _, hm⟩
    split at hm
    · obtain ⟨s', hs', e⟩ := List.mem_map.mp hm
      cases e
      exact (axisCheck_correct _ _).mp (List.mem_filter.mp hs').2
    · simp at hm
  · intro h
    have check := (axisCheck_correct _ _).mpr h
    rcases h with ⟨pos, htl, htr, _, hbr⟩
    obtain ⟨hr, hc, ht⟩ := (tree_iff_bounds grid r c).mp htl
    obtain ⟨_, hw, _⟩ := (tree_iff_bounds grid r (c + side)).mp htr
    obtain ⟨hh, _, _⟩ := (tree_iff_bounds grid (r + side) (c + side)).mp hbr
    refine ⟨r, c, ⟨hr, hc⟩, ?_⟩
    simp only [ht, ite_true]
    change 0 < side at pos
    apply List.mem_map.mpr
    refine ⟨side, List.mem_filter.mpr ⟨List.mem_range'_1.mpr ⟨?_, ?_⟩, check⟩, rfl⟩ <;>
      omega

theorem axisAlignedSquares_nodup (grid : Grid) : (axisAlignedSquares grid).Nodup := by
  rw [axis_eq_candidates]
  apply nodup_grouped _ _ (fun s => (s.row, s.col)) (locations_nodup grid)
  · rintro ⟨r, c⟩
    dsimp
    split
    · exact nodup_map_of_injective _ _ (fun _ _ h => congrArg Square.side h)
        ((List.nodup_range' 1).filter _)
    · exact .nil
  · rintro ⟨r, c⟩ s hs
    dsimp at hs
    split at hs
    · obtain ⟨side, _, rfl⟩ := List.mem_map.mp hs
      rfl
    · simp at hs

private theorem listedTrees_mem (grid : Grid) (p : Point) :
    p ∈ listedTrees grid ↔ TreeAt grid p := by
  rcases p with ⟨r, c⟩
  constructor
  · intro h
    obtain ⟨⟨r', c'⟩, hm, e⟩ := List.mem_map.mp h
    cases e
    have ⟨hl, ht⟩ := List.mem_filter.mp hm
    have ⟨hr, hc⟩ := (mem_locations grid r' c').mp hl
    exact ⟨by simp, by simp, (tree_iff_bounds grid r' c').mpr ⟨hr, hc, ht⟩⟩
  · rintro ⟨hr, hc, ht⟩
    obtain ⟨hb, hw, hv⟩ := (tree_iff_bounds grid r.toNat c.toNat).mp ht
    exact List.mem_map.mpr ⟨(r.toNat, c.toNat),
      List.mem_filter.mpr ⟨(mem_locations grid _ _).mpr ⟨hb, hw⟩, hv⟩,
      Prod.ext (Int.toNat_of_nonneg hr) (Int.toNat_of_nonneg hc)⟩

private theorem listedTrees_nodup (grid : Grid) : (listedTrees grid).Nodup := by
  apply nodup_map_of_injective _ _ ?_ ((locations_nodup grid).filter _)
  rintro ⟨r, c⟩ ⟨r', c'⟩ h
  have hr := congrArg (fun p : Point => p.1.toNat) h
  have hc := congrArg (fun p : Point => p.2.toNat) h
  exact Prod.ext hr hc

/-- Part 2 accepts precisely the clockwise squares in canonical orientation. -/
theorem rotatedSquares_mem (grid : Grid) (a b : Point) :
    (a, b) ∈ rotatedSquares grid ↔ Canonical a b ∧ ClockwiseSquare grid a b := by
  have pairs : (a, b) ∈ squarePairs grid ↔ TreeAt grid a ∧ TreeAt grid b := by
    simp [squarePairs, listedTrees_mem]
  simp only [rotatedSquares, List.mem_filter, pairs, accepted, Bool.and_eq_true,
    decide_eq_true_eq]
  constructor
  · rintro ⟨⟨ha, hb⟩, hc, ht⟩
    exact ⟨hc, (rotatedCheck_correct grid a b hc ha hb).mp ht⟩
  · rintro ⟨hc, hs⟩
    exact ⟨⟨hs.2.1, hs.2.2.1⟩, hc, (rotatedCheck_correct grid a b hc hs.2.1 hs.2.2.1).mpr hs⟩

theorem rotatedSquares_nodup (grid : Grid) : (rotatedSquares grid).Nodup := by
  apply List.Pairwise.filter
  apply nodup_grouped _ _ Prod.fst (listedTrees_nodup grid)
  · intro a
    exact nodup_map_of_injective _ _ (fun _ _ h => congrArg Prod.snd h) (listedTrees_nodup grid)
  · intro a p hp
    obtain ⟨b, _, rfl⟩ := List.mem_map.mp hp
    rfl

private theorem opposite_cycle (a b : Point) :
    opposite (opposite a b) (opposite b (opposite a b)) = a := by
  apply Prod.ext <;> simp [opposite] <;> omega

private theorem clockwise_next (grid : Grid) (a b : Point) (h : ClockwiseSquare grid a b) :
    ClockwiseSquare grid b (opposite a b) := by
  refine ⟨?_, h.2.2.1, h.2.2.2.1, h.2.2.2.2, ?_⟩
  · intro e
    have hr := congrArg Prod.fst e
    have hc := congrArg Prod.snd e
    apply h.1
    apply Prod.ext <;> simp [opposite] at hr hc <;> omega
  · rw [opposite_cycle]
    exact h.2.1

/-- Of the four possible starting edges of any clockwise square, exactly one
occurs in the Part 2 enumeration. -/
theorem one_start_per_square (grid : Grid) (a b : Point) (h : ClockwiseSquare grid a b) :
    let c := opposite a b
    let d := opposite b c
    let edges := [(a, b), (b, c), (c, d), (d, a)]
    ∃ edge, (edge ∈ edges ∧ edge ∈ rotatedSquares grid) ∧
      ∀ other, other ∈ edges → other ∈ rotatedSquares grid → other = edge := by
  let c := opposite a b
  let d := opposite b c
  change ∃ edge, (edge ∈ [(a, b), (b, c), (c, d), (d, a)] ∧ edge ∈ rotatedSquares grid) ∧
    ∀ other, other ∈ [(a, b), (b, c), (c, d), (d, a)] →
      other ∈ rotatedSquares grid → other = edge
  have close : opposite c d = a := opposite_cycle a b
  have hbc : ClockwiseSquare grid b c := clockwise_next grid a b h
  have hcd : ClockwiseSquare grid c d := clockwise_next grid b c hbc
  have hda : ClockwiseSquare grid d a := close ▸ clockwise_next grid c d hcd
  have hab' : (a, b) ∈ rotatedSquares grid ↔ Canonical a b := by simp [rotatedSquares_mem, h]
  have hbc' : (b, c) ∈ rotatedSquares grid ↔ Canonical b c := by simp [rotatedSquares_mem, hbc]
  have hcd' : (c, d) ∈ rotatedSquares grid ↔ Canonical c d := by simp [rotatedSquares_mem, hcd]
  have hda' : (d, a) ∈ rotatedSquares grid ↔ Canonical d a := by simp [rotatedSquares_mem, hda]
  have nonzero : b.1 - a.1 ≠ 0 ∨ b.2 - a.2 ≠ 0 := by
    by_cases hr : b.1 - a.1 = 0
    · right
      intro hc
      exact h.1 (Prod.ext (by omega) (by omega))
    · exact Or.inl hr
  have H := canonicalDirection_unique (b.1 - a.1) (b.2 - a.2) nonzero
  have B : Canonical b c ↔ 0 ≤ b.2 - a.2 ∧ 0 < -(b.1 - a.1) := by
    simp only [Canonical, c, opposite]
    omega
  have C : Canonical c d ↔ 0 ≤ -(b.1 - a.1) ∧ 0 < -(b.2 - a.2) := by
    simp only [Canonical, c, d, opposite]
    omega
  have D : Canonical d a ↔ 0 ≤ -(b.2 - a.2) ∧ 0 < b.1 - a.1 := by
    simp only [Canonical, c, d, opposite]
    omega
  have A : Canonical a b ↔ 0 ≤ b.1 - a.1 ∧ 0 < b.2 - a.2 := by
    simp only [Canonical]
    omega
  simp only [A] at hab'
  simp only [B] at hbc'
  simp only [C] at hcd'
  simp only [D] at hda'
  by_cases ha : 0 ≤ b.1 - a.1 ∧ 0 < b.2 - a.2 <;>
    by_cases hb : 0 ≤ b.2 - a.2 ∧ 0 < -(b.1 - a.1) <;>
    by_cases hc : 0 ≤ -(b.1 - a.1) ∧ 0 < -(b.2 - a.2) <;>
    by_cases hd : 0 ≤ -(b.2 - a.2) ∧ 0 < b.1 - a.1 <;>
    simp [*] at H
  all_goals
    first
    | refine ⟨(a, b), ?_, ?_⟩ <;> grind
    | refine ⟨(b, c), ?_, ?_⟩ <;> grind
    | refine ⟨(c, d), ?_, ?_⟩ <;> grind
    | refine ⟨(d, a), ?_, ?_⟩ <;> grind

/-- Both answers count complete, duplicate-free enumerations on the parsed grid. -/
theorem solve_correct (input : String) :
    let grid := parse input
    ∃ (aligned : List Square) (rotated : List (Point × Point)),
      aligned.Nodup ∧ rotated.Nodup ∧
      (∀ s, s ∈ aligned ↔ AxisSquare grid s) ∧
      (∀ a b, (a, b) ∈ rotated ↔ Canonical a b ∧ ClockwiseSquare grid a b) ∧
      solve input = (aligned.length, rotated.length) := by
  dsimp only
  refine ⟨axisAlignedSquares (parse input), rotatedSquares (parse input),
    axisAlignedSquares_nodup _, rotatedSquares_nodup _, axisAlignedSquares_mem _,
    rotatedSquares_mem _, ?_⟩
  rw [solve, count_eq_length]

end Proofs.Day03
