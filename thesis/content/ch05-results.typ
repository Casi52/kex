#import "../setup.typ": *

= Results

This chapter reports the empirical output of the experiment that was carried out as described in the previous chapter.

The conducted experiment produced `2037` raw result rows and `987` final-evaluation rows. In this case a row is a single evaluation instance. This includes the non-training baseline methods, and checkpoints.

The experiment used `21` mazes: three wall densities (`0.15`, `0.25`, and `0.35`) with seven mazes per density. The trained methods were Q-Learning, Reward-only GA, Shaped GA, GA #sym.arrow Q-Learning, and Q-Learning #sym.arrow GA. Each trained method was run with five seeds per maze, giving `35` trained runs per wall density and method. Random walk, Greedy Manhattan, and BFS were included as diagnostic baselines. The trained methods had checkpoints recorded at `50 000`, `100 000`, and `150 000` environment steps.

#figure(
  table(
    columns: (auto, auto, auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Raw rows*], [*Final rows*], [*Wall density levels*], [*Maze count*]
    ),
    $2037$,
    $987$,
    $0.15, 0.25, 0.35$,
    $21$
  ),
  caption: "Result rows and final-evaluation rows."
)

#figure(
  table(
    columns: (auto, auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Trained methods*], [*Diagnostic baselines*], [*Checkpoint steps*]
    ),
    table.cell(stroke: 1pt)[
      Q-Learning, \
      Reward-only @ga, \
      Shaped @ga, \
      GA#sym.arrow Q-Learning, \
      Q-Learning#sym.arrow @ga
    ],
    table.cell(stroke: 1pt)[
      Random Walk, \
      Greedy Manhattan, \
      BFS
    ],
    table.cell(stroke: 1pt)[
      50 000, \
      100 000, \
      150 000
    ]
  ),
  caption: "Methods summary."
)

== BFS validation

BFS solved all accepted mazes. For every wall density, the BFS rollout path length matched the recorded optimal path length. It is therefore possible to confirm that all mazes were solvable and that the stored shortest-path lengths were consistent with the BFS evaluation. @bfs_validation below illustrates this.

#figure(
  table(
  columns: (auto, auto, auto, auto),
  inset: 4pt,
  align: horizon,
  table.header(
    [*Wall density*], [*BFS successes*], [*Path matches*], [*Median BFS path length*]
  ),
  $0.15$,
  $"7/7"$,
  $"7/7"$,
  $50$,
  $0.25$,
  $"7/7"$,
  $"7/7"$,
  $56$,
  $0.35$,
  $"7/7"$,
  $"7/7"$,
  $56$
),
caption: "BFS validation."
) <bfs_validation>

== Final Success

Final success means that the final deterministic policy reached the goal during evaluation. Among the trained methods, Q-Learning had the highest final success count at all three densities. It solved `32/35` runs at density `0.15`, `25/35` runs at density `0.25`, and `25/35` runs at density `0.35`. @ga #sym.arrow Q-Learning solved `1/35`, `9/35`, and `23/35` runs across the same density levels. The Reward-only @ga, Shaped @ga, and Q-Learning #sym.arrow @ga did not solve any final evaluations in this run. @training_success_vs_final_success shows this.

#figure(
  table(
    columns: (auto, auto, auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Method*], [*0.15*], [*0.25*], [*0.35*]
    ),
    $"Q-Learning"$,
    $"32/35"$,
    $"25/35"$,
    $"25/35"$,
    $"Reward-only GA"$,
    $"0/35"$,
    $"0/35"$,
    $"0/35"$,
    $"Shaped GA"$,
    $"0/35"$,
    $"0/35"$,
    $"0/35"$,
    $"GA"#sym.arrow"Q-Learning"$,
    $"1/35"$,
    $"9/35"$,
    $"23/35"$,
    $"Q-Learning"#sym.arrow"GA"$,
    $"0/35"$,
    $"0/35"$,
    $"0/35"$
  ),
  caption: "Final success by method and wall density."
)

#figure(
  image("figures/training_success_vs_final_success.png", width: 120%),
  caption: [
    Training-success counts and final deterministic-policy successes by method and wall density.
  ],
) <training_success_vs_final_success>

The diagnostic baselines did not solve the mazes through Random Walk or Greedy Manhattan evaluation. BFS solved all mazes, though it has been skipped in this graph to emphasize on the relevant methods.

== Checkpoint Progress

As seen in @median_steps_to_first_solution at density `0.15`, Q-Learning recorded no final-policy checkpoint successes at `50 000` or `100 000` steps, then reached `32/35` successes at `150 000` steps. At density `0.25`, Q-Learning moved from `0/35` at `50 000` steps to `5/35` at `100 000` steps and `25/35` at `150 000` steps. At density `0.35`, Q-Learning moved from `0/35` to `8/35` and then `25/35` across the same checkpoints.

For @ga #sym.arrow Q-Learning, the final checkpoint recorded `1/35`, `9/35`, and `23/35` successes across densities `0.15`, `0.25`, and `0.35`. The Reward-only @ga, Shaped @ga, and Q-Learning #sym.arrow @ga recorded no final-policy checkpoint successes at `150 000` steps. This is reflected in @success_rate_by_checkpoint.

#figure(
  image("figures/success_rate_by_checkpoint.png", width: 120%),
  caption: [
    Checkpoint success rate across training progress by method and wall density.
  ],
) <success_rate_by_checkpoint>

Important to note that the purple graph (Q-Learning #sym.arrow @ga) is overlapping the orange (Shaped @ga) and blue (Reward-only @ga) graph in @success_rate_by_checkpoint.

#figure(
  image("figures/median_steps_to_first_solution.png", width: 120%),
  caption: [
    Median environment steps to first successful training solution by method and wall density.
  ],
) <median_steps_to_first_solution>

== Path Quality

We report path optimality ratio only for successful final evaluations as seen in @final_path_optimality. A value of `1.0` means that the final path had the same length as the BFS shortest path. All successful trained-method final evaluations had median path optimality ratio `1.0` in the grouped summary.

#figure(
  image("figures/final_path_optimality_ratio.png", width: 120%),
  caption: [
    Final path optimality ratio among successful deterministic-policy evaluations.
  ],
) <final_path_optimality>
\
Failure-aware path score includes failed final evaluations by assigning failed rollouts a penalty score. This keeps unsuccessful policies visible in the route-quality summary. Q-Learning matched the BFS-level median failure-aware score at all three densities. @ga #sym.arrow Q-Learning matched that score at density `0.35`, while its median failure-aware score at densities `0.15` and `0.25` stayed at the failed-rollout penalty level because fewer than half of its runs succeeded there. This can be seen in @failure_aware_path_score.

#figure(
  image("figures/failure_aware_path_score_by_density.png", width: 120%),
  caption: [
    Failure-aware final path score across wall densities and methods.
  ],
) <failure_aware_path_score>

== Hybrid Handoff

Looking at @handoff_to_final reveals that when the hybrid handoff point was recorded at `50 000` environment steps, then neither hybrid direction had any successful handoff policies in the grouped results. For @ga #sym.arrow Q-Learning, the median handoff-to-final path-score change was `0`, `0`, and `151` across densities `0.15`, `0.25`, and `0.35`. For Q-Learning #sym.arrow @ga, the median handoff-to-final path-score change was `0` at all three densities.

#figure(
  image("figures/handoff_to_final_improvement.png", width: 120%),
  caption: [
    Handoff-to-final path score improvement for hybrid methods.
  ],
) <handoff_to_final>

== Runtime

@wall_clock_time shows that wall-clock time which was measured separately from the environment-step fairness budget. The median training times for Q-Learning were about `1.50-1.52` seconds per trained group across the three densities. The Reward-only @ga and Shaped @ga runs were about `0.37-0.40` seconds. GA #sym.arrow Q-Learning was about `1.29-1.32` seconds, and Q-Learning #sym.arrow @ga was about `0.59-0.62` seconds.

The diagnostic baselines and BFS were much smaller in wall-clock time than the trained methods, but importantly are not part of the trained-run budget comparison which is why they are empty in @wall_clock_time.

#figure(
  image("figures/wall_clock_time_by_algorithm.png", width: 120%),
  caption: [
    Median wall-clock training time by algorithm and wall density.
  ],
) <wall_clock_time>

== Summary

The run produced three main observations for later discussion. First, Q-Learning had the highest final success count among trained methods at all three densities. Secondly, @ga #sym.arrow Q-Learning showed increasing final success as density rose, with `23/35` final successes at density `0.35`, while Q-Learning #sym.arrow @ga did not produce final successes in this particular run. Lastly, successful trained-method policies had median path optimality ratio `1.0`, so the successful final policies followed shortest-path-length routes in the grouped summary.
