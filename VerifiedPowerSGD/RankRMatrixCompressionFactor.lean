namespace VerifiedPowerSGD.RankRMatrixCompressionFactor

/-- A rank-`4` PowerSGD factorization of a `4096 × 4096` matrix stores
`4 · (4096 + 4096) = 32768` factor entries. -/
theorem rank4_factor_entry_count_4096 :
    4 * (4096 + 4096) = 32768 := by
  decide

/-- The dense `4096 × 4096` weight stores `16777216` entries. -/
theorem dense_4096_square_entry_count :
    4096 * 4096 = 16777216 := by
  decide

/-- Those `32768` factor entries, scaled by the `512×` budget, recover the dense entry count. -/
theorem rank4_512x_budget_matches_dense_4096_count :
    512 * 32768 = 16777216 := by
  decide

/-- PowerSGD rank-`4` factors of a `4096 × 4096` matrix store `512` times fewer
entries than the dense weight: `mn = 512 · r · (m + n)`. -/
theorem rank4_powersgd_compresses_4096_square_matrix_by_512x :
    4096 * 4096 = 512 * (4 * (4096 + 4096)) := by
  decide

end VerifiedPowerSGD.RankRMatrixCompressionFactor
