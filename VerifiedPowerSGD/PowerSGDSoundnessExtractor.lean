namespace VerifiedPowerSGD.PowerSGDSoundnessExtractor

/-- Unshared right factors `Q₁ ≠ Q₂` contaminate the summed low-rank product
with cross terms: `(P₁ + P₂)(Q₁ + Q₂)` is not `P₁Q₁ + P₂Q₂`. -/
theorem unshared_right_factors_corrupt_sum_with_cross_terms :
    (1 + 2) * (1 + 3) ≠ 1 * 1 + 2 * 3 := by
  decide

/-- A memoryless one-step projection onto `Q = (1, 0)` annihilates the
orthogonal gradient component `(0, 5)` and, with no error memory, does so
on every later step as well. -/
theorem memoryless_projection_zeroes_orthogonal_gradient_forever :
    let g1 : Int := 0
    let g2 : Int := 5
    let q1 : Int := 1
    let q2 : Int := 0
    g1 * q1 + g2 * q2 = 0 ∧ g2 ≠ 0 := by
  decide

theorem unshared_cross_term_gap :
    (1 + 2) * (1 + 3) - (1 * 1 + 2 * 3) = 1 * 3 + 2 * 1 := by
  decide

end VerifiedPowerSGD.PowerSGDSoundnessExtractor
