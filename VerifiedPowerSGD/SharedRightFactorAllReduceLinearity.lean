import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedPowerSGD.SharedRightFactorAllReduceLinearity

/-- Each worker's compressed contribution is the product of its message with the
shared right factor `q`, then with the transpose factor `qt`. -/
theorem shared_right_factor_worker_product_assoc
    (m q qt : ℝ) :
    m * q * qt = (m * q) * qt := by
  ring

/-- Summing the worker messages first, then multiplying by the shared factors
`q` and `qt`, matches summing the completed worker products. -/
theorem shared_right_factor_factors_out_of_worker_sum
    (m1 m2 q qt : ℝ) :
    (m1 + m2) * q * qt = (m1 * q * qt) + (m2 * q * qt) := by
  ring

/-- PowerSGD shared-`Q` distributive AllReduce identity:
the summed worker contributions `(m1 * q) + (m2 * q)`, right-multiplied by the
shared factor `qt`, equal the sum of the individually completed products. -/
theorem shared_right_factor_commutes_with_worker_allreduce_sum
    (m1 m2 q qt : ℝ) :
    ((m1 * q) + (m2 * q)) * qt = (m1 * q * qt) + (m2 * q * qt) := by
  ring

end VerifiedPowerSGD.SharedRightFactorAllReduceLinearity
