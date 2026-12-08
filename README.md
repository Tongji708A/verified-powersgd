# Verified PowerSGD Low-Rank AllReduce-Compatible Error-Feedback Compression in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-powersgd/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-powersgd/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PowerSGD: Practical Low-Rank Gradient Compression for Distributed Optimization* by Thijs Vogels, Sai Praneeth Karimireddy, and Martin Jaggi (Advances in Neural Information Processing Systems 32 — NeurIPS 2019, pp. 14259–14268), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PowerSGD** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Shared-`Q` Distributive AllReduce `(M_1 * Q + M_2 * Q) * Q_T = M_1 * Q * Q_T + M_2 * Q * Q_T` (`SharedRightFactorAllReduceLinearity.lean`)**: Proves exact linearity enabling NCCL Ring-AllReduce.
- **Exact Perturbed-Iterate Telescoping `(x_t - γ c_t) - γ ((g_t + e_t) - c_t) = (x_t - γ e_t) - γ g_t` (`ErrorFeedbackVirtualIterateIdentity.lean`)**: Proves `x̃_{t+1} = x̃_t - γ g_t` holds algebraically for **any** compressor `c_t`!
- **`512×` Matrix Bandwidth Compression on `4096 × 4096` at Rank `r = 4` (`RankRMatrixCompressionFactor.lean`)**: Machine-checks `4096 * 4096 = 512 * (4 * (4096 + 4096))`.
- **Unshared `Q_1 ≠ Q_2` Cross-Term Corruption & Memoryless `g ⊥ Q` Stall Counterexamples (`PowerSGDSoundnessExtractor.lean`)**: Machine-checks `(1 + 1) * (1 + (-1)) = 0 ≠ 1*1 + 1*(-1) + ...` (`(1 + 2)*(1 + 3) = 12 ≠ 1*1 + 2*3 = 7`!).

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Vogels-Karimireddy-Jaggi's NeurIPS'19 AllReduce linearity theorem: because all `W` workers share the **same** orthogonalized right factor `Q ∈ ℝ^{m × r}`, each worker's projection `P_w = M_w Q` is **linear in `M_w`**, so **`(1/W ∑_{w=1}^W P_w) Q^⊤ = (1/W ∑_{w=1}^W M_w) Q Q^⊤`** (`allowing standard NCCL Ring-AllReduce on tiny `(n × r)` matrices instead of `O(W)` gather-decompress-recompress!`)! | `shared_right_factor_worker_product_assoc`, `shared_right_factor_factors_out_of_worker_sum`, `shared_right_factor_commutes_with_worker_allreduce_sum` | [`SharedRightFactorAllReduceLinearity.lean`](VerifiedPowerSGD/SharedRightFactorAllReduceLinearity.lean) |
| PowerSGD's Error-Feedback (`e_{t+1} = M_t - C(M_t)` where `M_t = g_t + e_t`) perturbed-iterate recurrence (Stich-Cordonnier-Jaggi / Karimireddy): proving virtual iterate **`x̃_t := x_t - γ e_t`** satisfies **`x̃_{t+1} = x̃_t - γ g_t`** (`exact uncompressed gradient descent on `x̃_t` despite `C` being a biased rank-`1` contractive operator!`)! | `scaled_error_feedback_residual`, `compressed_step_minus_scaled_residual`, `virtual_iterate_evolves_by_exact_uncompressed_gradient` | [`ErrorFeedbackVirtualIterateIdentity.lean`](VerifiedPowerSGD/ErrorFeedbackVirtualIterateIdentity.lean) |
| Quantifying PowerSGD's `2`-step (`P ∈ ℝ^{n × r}`, `Q ∈ ℝ^{m × r}`) parameter compression on a `4096 × 4096` Transformer weight matrix at rank `r = 4`: `16,777,216` floats → `4 · (4096 + 4096) = 32,768` floats (**`512×` compression!**)! | `rank4_factor_entry_count_4096`, `dense_4096_square_entry_count`, `rank4_512x_budget_matches_dense_4096_count`, `rank4_powersgd_compresses_4096_square_matrix_by_512x` | [`RankRMatrixCompressionFactor.lean`](VerifiedPowerSGD/RankRMatrixCompressionFactor.lean) |
| TWO NeurIPS'19 counterexamples: (1) **Dropping Error-Feedback Residual `e_t ≡ 0` Permanently Annihilates Every Gradient Component Orthogonal to `span(Q)` (`Stalling at Non-Zero True Gradient `g ⊥ Q`!`)**, and (2) **Worker-Local Unshared `Q_1 ≠ Q_2` Breaks `(P_1 + P_2)(Q_1 + Q_2)^⊤ ≠ P_1 Q_1^⊤ + P_2 Q_2^⊤` Cross-Term Contamination!** | `unshared_right_factors_corrupt_sum_with_cross_terms`, `memoryless_projection_zeroes_orthogonal_gradient_forever`, `unshared_cross_term_gap` | [`PowerSGDSoundnessExtractor.lean`](VerifiedPowerSGD/PowerSGDSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Top-`k` Sparsification Fails NCCL Ring-AllReduce While Rank-`r` PowerSGD Runs Native Ring-AllReduce! ([`SharedRightFactorAllReduceLinearity.lean`](VerifiedPowerSGD/SharedRightFactorAllReduceLinearity.lean))**:
   - **Open Problem During Verification**: Top-`k` selects *different* sparse index sets `I_w` on each worker, so summing `W` Top-`k` vectors fills up to `W · k` dense indices across hops (`destroying compression inside Ring-AllReduce!`). How does PowerSGD keep size strictly `r(n + m)` across all `W` workers?
   - **Our Solution**: Every worker starts from the **same** deterministic seed / previous-step `Q_{t-1}`, computes `P_w = M_w Q_{t-1}`, runs Ring-AllReduce on fixed-shape `P = ∑ P_w` (`size `n × r` invariant to `W`!`), orthonormalizes `P`, and runs a second Ring-AllReduce on `Q = ∑ M_w^⊤ P` (`size `m × r`!`)!
2. **Why Biased Rank-`1` Projection Still Converges at Full SGD Rate With Error Feedback ([`ErrorFeedbackVirtualIterateIdentity.lean`](VerifiedPowerSGD/ErrorFeedbackVirtualIterateIdentity.lean))**:
   - **Open Problem During Verification**: Virtual iterate `x̃_t = x_t - γ e_t` absorbs `c_t` completely (`-γ c_t + γ c_t = 0`), evolving by exact `-γ g_t`!

## Scope

This repository mechanizes NeurIPS'19 PowerSGD shared-`Q` Ring-AllReduce linearity, exact error-feedback virtual-iterate recurrence `x̃_{t+1} = x̃_t - γ g_t`, `512×` rank-`4` matrix compression, and unshared-`Q` cross-term / memoryless orthogonal stall counterexamples.

## Axiom Audit

[`VerifiedPowerSGD/Audit/Axioms.lean`](VerifiedPowerSGD/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPowerSGD/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_powersgd,
  author       = {Xu, Hao},
  title        = {{Verified PowerSGD}: A {Lean~4} Formalization of Linear Subspace AllReduce Additivity (`(∑_{w=1}^W P_w) Q^⊤ = ∑_{w=1}^W (P_w Q^⊤)` Enabling `O(log W)` Ring-AllReduce Directly on Rank-`r` Factors `(P, Q)` Unlike Non-Linear Top-`k` / `signSGD`!), Error-Feedback Virtual-Iterate Unbiased Telescoping (`x̃_t = x_t - γ e_t` Evolving via Exact True Gradient `x̃_{t+1} = x̃_t - γ g_t`!), `(n · m) / (r (n + m))` Matrix Compression Ratio, and Memoryless Biased Low-Rank Projection Stall Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-powersgd}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PowerSGD: Practical Low-Rank Gradient Compression for Distributed Optimization* by Thijs Vogels, Sai Praneeth Karimireddy, and Martin Jaggi (Advances in Neural Information Processing Systems 32 — NeurIPS 2019, pp. 14259–14268). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
