# Caption Stubs And Reference Prompts

Captions are intentionally observational. Causal interpretation belongs in the Discussion chapter.

## table_experiment_coverage

**Caption stub:** Table 1 summarizes the core artifact coverage used for the presentation packet.

**In-text prompt:** Use this table to state the evaluated profile, row counts, densities, maze count, method groups, and checkpoint steps.

## table_oracle_validation

**Caption stub:** Table 2 reports BFS oracle success and shortest-path agreement for each wall density.

**In-text prompt:** Use this table only as a solvability and optimal-path reference, not as a trained method comparison.

## table_final_success_reliability

**Caption stub:** Table 3 summarizes final-policy success, reward, failure-aware score, and loop diagnostics by method and wall density.

**In-text prompt:** Use this table to report final counts, rates, medians, and loop-detection values.

## table_checkpoint_learning

**Caption stub:** Table 4 reports checkpoint-level success, reward, failure-aware score, and loop counts for trained methods.

**In-text prompt:** Use this table with the checkpoint figure when describing recorded learning progress.

## table_path_quality

**Caption stub:** Table 5 separates successful-run optimality from the failure-aware path score used for all final evaluations.

**In-text prompt:** Use this table to keep successful-only path quality distinct from failed-run penalties.

## table_handoff_behavior

**Caption stub:** Table 6 reports the hybrid transfer-point metrics and median changes between handoff and final evaluation.

**In-text prompt:** Use this table when presenting transfer-point values and final deltas for the two hybrid directions.

## table_runtime

**Caption stub:** Table 7 summarizes wall-clock training time by method and wall density.

**In-text prompt:** Use this table together with the runtime figure when reporting practical runtime cost.

## figure_success_rate_by_checkpoint

**Caption stub:** Figure 1 shows final-policy success rates recorded at each checkpoint.

**In-text prompt:** Use this figure to describe the recorded checkpoint trajectory by method.

## figure_median_steps_to_first_solution

**Caption stub:** Figure 2 shows median environment steps to first training success.

**In-text prompt:** Use this figure to report the training-step values for methods with recorded first successes.

## figure_final_path_optimality_ratio

**Caption stub:** Figure 3 shows the median path optimality ratio for successful final evaluations.

**In-text prompt:** Use this figure only for successful-run path optimality reporting.

## figure_failure_aware_path_score_by_density

**Caption stub:** Figure 4 shows median failure-aware path score by method and wall density.

**In-text prompt:** Use this figure to include failed final evaluations in route-quality reporting.

## figure_training_success_vs_final_success

**Caption stub:** Figure 5 compares training-success counts with final deterministic-policy successes.

**In-text prompt:** Use this figure to keep training successes separate from final-policy successes.

## figure_handoff_to_final_improvement

**Caption stub:** Figure 6 shows median handoff-to-final path-score change for hybrid methods.

**In-text prompt:** Use this figure when reporting transfer-point to final-evaluation deltas.

## figure_wall_clock_time_by_algorithm

**Caption stub:** Figure 7 shows median wall-clock training time by method and wall density.

**In-text prompt:** Use this figure to report practical runtime cost.
