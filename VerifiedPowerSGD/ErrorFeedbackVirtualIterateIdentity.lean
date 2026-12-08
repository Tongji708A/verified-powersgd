import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedPowerSGD.ErrorFeedbackVirtualIterateIdentity

/-- Scaling the error-feedback residual distributes over the accumulated gradient
and the compressor correction. -/
lemma scaled_error_feedback_residual
    (e_t g_t c_t gamma : ℝ) :
    gamma * ((g_t + e_t) - c_t) = gamma * g_t + gamma * e_t - gamma * c_t := by
  ring

/-- The compressed parameter step minus the scaled residual equals the exact
uncompressed gradient step on the perturbed virtual iterate. -/
lemma compressed_step_minus_scaled_residual
    (x_t e_t g_t c_t gamma : ℝ) :
    (x_t - gamma * c_t) - gamma * ((g_t + e_t) - c_t)
      = (x_t - gamma * e_t) - gamma * g_t := by
  ring

/-- Error-feedback perturbed virtual iterate: the compressed step and residual
update cancel, so the virtual iterate moves by the exact uncompressed gradient. -/
theorem virtual_iterate_evolves_by_exact_uncompressed_gradient
    (x_t e_t g_t c_t gamma : ℝ) :
    let x_next := x_t - gamma * c_t
    let e_next := (g_t + e_t) - c_t
    x_next - gamma * e_next = (x_t - gamma * e_t) - gamma * g_t := by
  dsimp
  ring

end VerifiedPowerSGD.ErrorFeedbackVirtualIterateIdentity
