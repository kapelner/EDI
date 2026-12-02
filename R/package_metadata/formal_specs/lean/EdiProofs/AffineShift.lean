import Mathlib

/-!
# EDI: the affine-shift identity behind the closed-form randomization CI

Target 1 (`affine_shift_abstract`, `ols_affine_shift`):
  t0_b(δ) = t0_b(0) + δ (1 - c_b),  c_b = statistic_b applied to w_obs,
for any statistic that is linear in the response, uses a design/stacking map that does not
depend on δ, and returns exactly 1 on the draw's own treatment vector. For OLS that last
condition is (ZᵀZ)⁻¹ZᵀZ = I, i.e. full column rank, with the treatment vector equal to
column j of the draw's design.

Target 2 (`closed_form_ci_contains_accepted`): every δ the exact test accepts lies inside an
accepted gap between consecutive breakpoints (the gap the R code probes), **unless δ is
itself a breakpoint**. `isolated_breakpoint_counterexample` shows that exception is real.
-/

open Matrix

namespace EdiProofs

/-! ## Target 1: the lemma -/

section Abstract
variable {R : Type*} [CommRing R]
variable {M N : Type*} [AddCommGroup M] [Module R M] [AddCommGroup N] [Module R N]

/-- Observed data lives in `M`, draw-b data in `N`. `Rb` is draw b's resampling/stacking map
and `φ` its statistic; both are fixed for the draw (they do not depend on δ). Under the
sharp null with shift δ the imputed control response is `y - δ • wObs` (impute), and draw b
sees `Rb (y - δ • wObs) + δ • wb` (then permute). -/
theorem affine_shift_abstract (Rb : M →ₗ[R] N) (φ : N →ₗ[R] R)
    (y wObs : M) (wb : N) (hφ : φ wb = 1) (δ : R) :
    φ (Rb (y - δ • wObs) + δ • wb) = φ (Rb y) + δ * (1 - φ (Rb wObs)) := by
  simp only [map_add, map_sub, map_smul, smul_eq_mul, hφ]
  ring

end Abstract

section OLS
variable {K : Type*} [Field K]
variable {m n p : Type*} [Fintype m] [Fintype n] [Fintype p] [DecidableEq p]

/-- The j-th OLS coefficient, e_jᵀ (ZᵀZ)⁻¹ Zᵀ v. -/
noncomputable def olsCoef (Z : Matrix n p K) (j : p) (v : n → K) : K :=
  (((Zᵀ * Z)⁻¹ * Zᵀ) *ᵥ v) j

/-- Full rank is exactly what makes the coefficient of a design column equal 1. -/
theorem olsCoef_design_column (Z : Matrix n p K) (hZ : IsUnit (Zᵀ * Z).det) (j : p) :
    olsCoef Z j (Z *ᵥ Pi.single j 1) = 1 := by
  unfold olsCoef
  rw [mulVec_mulVec, Matrix.mul_assoc, nonsing_inv_mul _ hZ, one_mulVec, Pi.single_eq_same]

/-- The lemma for OLS-type statistics: `Rb` maps the observed units to draw b's stacked rows
(bootstrap resample, KK pair differencing, ...), `Z` is draw b's design, and the stacked
treatment vector `wb` is its column `j`. -/
theorem ols_affine_shift (Z : Matrix n p K) (hZ : IsUnit (Zᵀ * Z).det) (j : p)
    (Rb : Matrix n m K) (y wObs : m → K) (wb : n → K)
    (hw : wb = Z *ᵥ Pi.single j 1) (δ : K) :
    olsCoef Z j (Rb *ᵥ (y - δ • wObs) + δ • wb)
      = olsCoef Z j (Rb *ᵥ y) + δ * (1 - olsCoef Z j (Rb *ᵥ wObs)) := by
  have h1 := olsCoef_design_column Z hZ j
  rw [← hw] at h1
  unfold olsCoef at *
  simp only [mulVec_add, mulVec_sub, mulVec_smul, Pi.add_apply, Pi.sub_apply,
    Pi.smul_apply, smul_eq_mul, h1]
  ring

end OLS

/-! ## Target 2: closed_form_ci_from_affine_null_draws

Model of the R code with tie tolerance 0: draw b is `A_b + δ c_b`; ties count in both tails
(`rand_tail_counts`); p-value is `min(1, 2(1 + min(ge, le)) / (1 + B))`
(`rand_pval_from_tail_counts`). -/

structure Draw where
  A : ℚ
  c : ℚ

def t0 (d : ℚ) (x : Draw) : ℚ := x.A + d * x.c
def geCount (ds : List Draw) (t d : ℚ) : ℕ := ds.countP (fun x => decide (t ≤ t0 d x))
def leCount (ds : List Draw) (t d : ℚ) : ℕ := ds.countP (fun x => decide (t0 d x ≤ t))
def pval (ds : List Draw) (t d : ℚ) : ℚ :=
  min 1 (2 * (1 + ((min (geCount ds t d) (leCount ds t d) : ℕ) : ℚ)) / (1 + ds.length))

/-- Breakpoint of a draw with nonzero slope: where it crosses t_obs. -/
def bp (t : ℚ) (x : Draw) : ℚ := (t - x.A) / x.c

/-- `d1` and `d2` lie strictly on the same side of `s`. -/
def SameSide (s d1 d2 : ℚ) : Prop := (d1 < s ∧ d2 < s) ∨ (s < d1 ∧ s < d2)

def bpSet (ds : List Draw) (t : ℚ) : Finset ℚ :=
  ((ds.filter (fun x => decide (x.c ≠ 0))).map (bp t)).toFinset

theorem mem_bpSet (ds : List Draw) (t s : ℚ) :
    s ∈ bpSet ds t ↔ ∃ x ∈ ds, x.c ≠ 0 ∧ bp t x = s := by
  simp [bpSet, and_assoc]

theorem t0_sub (x : Draw) (hc : x.c ≠ 0) (d t : ℚ) : t0 d x - t = x.c * (d - bp t x) := by
  unfold t0 bp
  field_simp
  ring

/-- One draw's tail membership is the same at any two δ on the same side of its breakpoint. -/
theorem tails_iff (x : Draw) (t d1 d2 : ℚ) (h : x.c = 0 ∨ SameSide (bp t x) d1 d2) :
    (t ≤ t0 d1 x ↔ t ≤ t0 d2 x) ∧ (t0 d1 x ≤ t ↔ t0 d2 x ≤ t) := by
  by_cases hc : x.c = 0
  · simp [t0, hc]
  have hs : SameSide (bp t x) d1 d2 := h.resolve_left hc
  have e1 := t0_sub x hc d1 t
  have e2 := t0_sub x hc d2 t
  unfold SameSide at hs
  rcases lt_or_gt_of_ne hc with hneg | hpos <;> rcases hs with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;>
    refine ⟨⟨fun h => ?_, fun h => ?_⟩, ⟨fun h => ?_, fun h => ?_⟩⟩ <;> nlinarith

/-- So the p-value is constant between consecutive breakpoints. -/
theorem pval_eq_of_same_side (ds : List Draw) (t d1 d2 : ℚ)
    (h : ∀ x ∈ ds, x.c = 0 ∨ SameSide (bp t x) d1 d2) :
    pval ds t d1 = pval ds t d2 := by
  have hge : geCount ds t d1 = geCount ds t d2 := by
    unfold geCount
    apply List.countP_congr
    intro x hx
    simpa using (tails_iff x t d1 d2 (h x hx)).1
  have hle : leCount ds t d1 = leCount ds t d2 := by
    unfold leCount
    apply List.countP_congr
    intro x hx
    simpa using (tails_iff x t d1 d2 (h x hx)).2
  unfold pval
  rw [hge, hle]

/-- A δ that is not a breakpoint, with breakpoints on both sides, sits in a gap (a, b) with no
breakpoint inside; the gap's midpoint (the R code's probe) is on δ's side of every breakpoint. -/
theorem gap_probe (S : Finset ℚ) (δ : ℚ) (hδ : δ ∉ S)
    (hl : (S.filter (· < δ)).Nonempty) (hr : (S.filter (δ < ·)).Nonempty) :
    ∃ a ∈ S, ∃ b ∈ S, a < δ ∧ δ < b ∧ (∀ s ∈ S, ¬ (a < s ∧ s < b)) ∧
      ∀ s ∈ S, SameSide s δ ((a + b) / 2) := by
  have haS : (S.filter (· < δ)).max' hl ∈ S.filter (· < δ) := Finset.max'_mem _ _
  have hbS : (S.filter (δ < ·)).min' hr ∈ S.filter (δ < ·) := Finset.min'_mem _ _
  set a := (S.filter (· < δ)).max' hl
  set b := (S.filter (δ < ·)).min' hr
  rw [Finset.mem_filter] at haS hbS
  have key : ∀ s ∈ S, (s < δ → s ≤ a) ∧ (δ < s → b ≤ s) := by
    intro s hs
    exact ⟨fun h => Finset.le_max' _ s (Finset.mem_filter.2 ⟨hs, h⟩),
      fun h => Finset.min'_le _ s (Finset.mem_filter.2 ⟨hs, h⟩)⟩
  refine ⟨a, haS.1, b, hbS.1, haS.2, hbS.2, ?_, ?_⟩
  · rintro s hs ⟨h1, h2⟩
    rcases lt_trichotomy s δ with h | h | h
    · have := (key s hs).1 h; linarith
    · exact hδ (h ▸ hs)
    · have := (key s hs).2 h; linarith
  · intro s hs
    unfold SameSide
    rcases lt_trichotomy s δ with h | h | h
    · right; have := (key s hs).1 h; constructor <;> linarith [haS.2, hbS.2]
    · exact (hδ (h ▸ hs)).elim
    · left; have := (key s hs).2 h; constructor <;> linarith [haS.2, hbS.2]

/-- **Target 2.** If the outer probes `pL` (left of every breakpoint) and `pR` (right of every
breakpoint) are rejected — the R code returns NULL otherwise — then every accepted δ that is
not a breakpoint lies in a gap (a, b) of consecutive breakpoints whose midpoint probe is
accepted. The R code returns [left end of first accepted gap, right end of last accepted gap],
so lo ≤ a < δ < b ≤ hi. -/
theorem closed_form_ci_contains_accepted (ds : List Draw) (t α δ pL pR : ℚ)
    (hpL : ∀ s ∈ bpSet ds t, pL < s) (hpR : ∀ s ∈ bpSet ds t, s < pR)
    (hL : pval ds t pL < α) (hR : pval ds t pR < α)
    (hacc : α ≤ pval ds t δ) (hnb : δ ∉ bpSet ds t) :
    ∃ a ∈ bpSet ds t, ∃ b ∈ bpSet ds t, a < δ ∧ δ < b ∧
      (∀ s ∈ bpSet ds t, ¬ (a < s ∧ s < b)) ∧ α ≤ pval ds t ((a + b) / 2) := by
  have transfer : ∀ q, (∀ s ∈ bpSet ds t, SameSide s δ q) → pval ds t δ = pval ds t q := by
    intro q hq
    apply pval_eq_of_same_side
    intro x hx
    by_cases hc : x.c = 0
    · exact Or.inl hc
    · exact Or.inr (hq _ ((mem_bpSet ds t _).2 ⟨x, hx, hc, rfl⟩))
  by_cases hl : ((bpSet ds t).filter (· < δ)).Nonempty
  · by_cases hr : ((bpSet ds t).filter (δ < ·)).Nonempty
    · obtain ⟨a, ha, b, hb, h1, h2, h3, h4⟩ := gap_probe _ δ hnb hl hr
      refine ⟨a, ha, b, hb, h1, h2, h3, ?_⟩
      rw [← transfer _ h4]
      exact hacc
    · exfalso
      have hside : ∀ s ∈ bpSet ds t, SameSide s δ pR := by
        intro s hs
        right
        refine ⟨?_, hpR s hs⟩
        rcases lt_trichotomy s δ with h | h | h
        · exact h
        · exact (hnb (h ▸ hs)).elim
        · exact (hr ⟨s, Finset.mem_filter.2 ⟨hs, h⟩⟩).elim
      have := transfer pR hside
      linarith
  · exfalso
    have hside : ∀ s ∈ bpSet ds t, SameSide s δ pL := by
      intro s hs
      left
      refine ⟨?_, hpL s hs⟩
      rcases lt_trichotomy s δ with h | h | h
      · exact (hl ⟨s, Finset.mem_filter.2 ⟨hs, h⟩⟩).elim
      · exact (hnb (h ▸ hs)).elim
      · exact h
    have := transfer pL hside
    linarith

/-- The breakpoint exception is real: two draws rising and two falling through t_obs = 0 at
the same δ = 1, plus 16 draws far above. With α = 2/5, δ = 1 is accepted (p = 10/21) while
both neighbouring gaps are rejected (p = 6/21), so no gap probe sees δ = 1 and the closed-form
CI misses it. The same thing happens with the real R function at B = 399 (5 + 5 draws). -/
def cexDraws : List Draw :=
  List.replicate 2 ⟨-1, 1⟩ ++ List.replicate 2 ⟨1, -1⟩ ++ List.replicate 16 ⟨100, 0⟩

theorem isolated_breakpoint_counterexample :
    pval cexDraws 0 1 = 10 / 21 ∧ pval cexDraws 0 (1 / 2) = 6 / 21 ∧
      pval cexDraws 0 (3 / 2) = 6 / 21 := by
  native_decide

#print axioms ols_affine_shift
#print axioms closed_form_ci_contains_accepted

end EdiProofs
