
= Old stuff


Recall the research question:

```text
Do hybrid combinations of Q-Learning and Genetic Algorithms improve learning speed or final policy quality (primarily but not exclusive to deterministic grid-maze solving), and does the direction matter?
```

The word "hybrid" in this context means that two methods are used in sequence, where the first method passes useful data to the second method. This project studies both directions:

- `GA -> Q-Learning`: a Genetic Algorithm first searches for a useful policy, and Q-Learning later on refines it.
- `Q-Learning -> GA`: Q-Learning first learns a useful policy, and a Genetic Algorithm then subsequently explores variations of it.

In a way it could be said the design compares the hybrids alternatives against standalone versions of the same algorithm families. This becomes important as a hybrid method is only interesting if it should improve on simpler alternatives or provides a meaningful means of trade-off. If a standalone method already solves the mazes quickly and reliably, then a more complex hybrid method would not be considered a useful optimization.

Four kinds of maze-solving methods will be used: 

1. Reinforcement learning, represented by tabular Q-Learning.
2. Evolutionary search, represented by Genetic Algorithms.
3. Evolution-to-reinforcement hybridization, represented by `GA -> Q-Learning`.
4. Reinforcement-to-evolution hybridization, represented by `Q-Learning -> GA`.

For the evolutionary search category, two Genetic Algorithm variants will be used: reward-only GA and shaped GA. Reward-only GA is a weaker baseline that only receives the task reward. Shaped GA is a stronger baseline that also receives additional guidance for making partial progress toward the goal. By including both it will help us separate two questions: whether evolution can solve the task at all, and whether the hybrid methods improve beyond a reasonably guided evolutionary baseline.

The experiment does not assume that hybrid methods are inherently superior. A meaningful outcome can be that one hybrid direction helps, that both help, that neither helps, or that the benefit is too small to justify the added runtime and algorithmic complexity.

== Maze-solving task

The given task is a two-dimensional grid maze, of course that implies that the maze is discrete as opposed to being continuous. The agent starts in the top-left cell of the grid and must reach the bottom-right cell to solve the maze. A cell is one square in the maze. Some cells are free, meaning the agent can stand on them, while other cells are walls, meaning the agent cannot enter them.

Each maze has size `15x15`, so there are at most 225 grid cells. The start cell is `(0, 0)` and the goal cell is `(14, 14)`, observe that we conventionally use zero-indexing. The first coordinate is the row and the second coordinate is the column, as per typical conventions. Conventionally, rows and columns are counted from zero, so `(0, 0)` is the upper-left corner and `(14, 14)` is the lower-right corner.

For every step, the agent chooses one of four actions:

```text
up, right, down, left
```

If the action moves the agent into a free cell, the agent moves there. If the action would move the agent into a wall or outside the maze boundary, the agent remains in the same cell. The action still counts as a step, even if the agent fails to move. This matters because a policy that repeatedly walks into walls must be penalized in the same way during both the training phase and evaluation phase.

In the scope of the methodology a policy is simply a rule for picking actions, like a tactic or a strategy. In this project, the final evaluated policies are deterministic. A deterministic policy always chooses the same action in the same state. For example, if the agent is in cell `(3, 7)`, a deterministic policy might always choose `right` from that cell. This makes the final evaluation easier to interpret, because success or failure is caused by the learned rule rather than by random exploration. However during training phase, randomness can occur more freely. 

An episode, which is also called a rollout for Genetic Algorithm evaluation, is defined as a single attempt to solve a maze. It starts at `(0, 0)` and ends on two conditions by union. Either it ends when the agent reaches the goal. Alternatively it ends when the maximum allowed number of steps has been used.

== Maze generation and difficulty levels

Our experiment will use random mazes, but we only accept mazes that satisfy structural validity requirements. It is important that the algorithms are not allowed to influence which mazes are accepted. Thus it should prevent the experiment from accidentally selecting mazes that are easy or hard for a particular method.

We generate mazes with three different wall densities:

#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Difficulty level*], [*Target wall desnity*]
    ),
    $"Easy"$, $"15%"$,
    $"Medium"$, $"25%"$,
    $"Hard"$, $"35%"$
  ),
  caption: "Difficulty to wall density."
)

Wall density is the approximate fraction of grid cells that are walls. Higher wall density should make a maze harder due to there being fewer valid paths and an increased number of dead ends. However, of course it should be noted that wall density alone does not fully determine difficulty. A maze with few walls can still contain misleading corridors, and a maze with many walls can still contain a direct route. For that reason, the experiment also records the shortest valid path length and the percentage of free cells reachable from the start cell.

We accept three mazes at each wall density, resulting in nine final test mazes:

```text
3 wall densities * 3 mazes per density = 9 final mazes
```

Each accepted maze must satisfy the following conditions:

- The start cell and goal cell must be free.
- A path from start to goal must exist.
- At least `80%` of free cells must be reachable from the start.
- The shortest path from start to goal must be between `35` and `120` actions through free cells.
- The maze must be accepted or rejected only because of its structure, not because of algorithm performance.

Solvability is verified using a @bfs. In this context, the @bfs explores all positions at distance 1 from the start, subsequently all positions at distance 2, and so on. Given an unweighted maze where every move has equal cost, then BFS always finds a shortest path if one exists. Here, it is used both to reject unsolvable mazes but also to record the optimal valid path length for accepted mazes.

For each wall density, any accepted maze should ideally cover a range of shortest path lengths:


#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Bin*], [*Shortest path length*]
    ),
    $"Short"$, $"35-55"$,
    $"Medium"$, $"56-85"$,
    $"Long"$, $"86-120"$
  ),
  caption: "Bin to path length."
)

This range is crucial since a set of mazes with same wall density could still end up too uniform. A mixture of path lengths makes it easier to see whether algorithms behave differently on simple routes, moderate routes, and longer routes where the risk for mistakes increase.

== Episode length and rollout cap

So each maze has a maximum number of steps per episode. We deem this is necessary since a bad deterministic policy could theoretically enter a loop forever. For example by moving between two cells repeatedly. Another example is by trying the same wall collision again and again over and over. Without a step cap, such a policy could make training or evaluation fail to terminate.

The maximum number of steps is chosen separately for each maze:

```text
max_steps_per_episode = min(450, max(150, 4 * optimal_path_length))
```

The term `optimal_path_length` is the length of the shortest path found by BFS. This formula gives easy mazes a smaller cap while still giving hard mazes enough room for inefficient but possibly successful routes. The lower bound of `150` prevents very short mazes from becoming too strict. The upper bound of `450` prevents long failed rollouts from consuming too much runtime.

The same cap will be used for all algorithms on the same maze as per fairness treatment and fairness design: if two methods fail on the same maze, they are assessed under the same maximum opportunity to solve it.

== Reward function

The environment uses a dense reward function. A reward function assigns a numerical score to the agent's actions. By "dense" it means that the agent receives feedback at every actionable step it takes and just at the goal. This makes learning more practical because the agent can better distinguish between normal movement, wall collisions, and actual successful completion.

The reward function is:

- `+100` for reaching the goal.
- `-1` for each valid non-terminal move.
- `-5` for attempting to move into a wall or outside the maze.

Trivially reaching the goal ends a given episode. The final move into the goal should receive exactly `+100`, not `+100 - 1`. Similarly, a wall or boundary collision receives exactly `-5`, not `-1 - 5`. These definitions remove ambiguity and ensure that every algorithm is evaluated with the same rewards.

The reward function encourages the agent to reach the goal, and more importantly to do so as efficiently as possible. Naturally, a shorter successful path receives fewer step penalties than a longer successful path. Collisions are harshly punished more than just valid movement. The idea is to discourage policies that repeatedly attempt to take blocked actions.

== Compared methods

We separate training methods from diagnostic baselines. A training method learns or searches for a policy using the environment. A diagnostic baseline is included to help interpret the results, but it is not considered to be a learned competitor in the same sense.

The trained methods are:
#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Method*], [*Role in the experiment*]
    ),
    $"Q-Learning "$, $"Reinforcement learning baseline"$,
    $"Reward-only GA"$, $"Weak evolutionary baseline"$,
    $"Shaped GA"$, $"Stronger evolutionary baseline"$,
    $"GA -> Q-Learning"$, "Hybrid direction from evolution to reinforcement learning",
    $"Q-Learning -> GA"$, "Hybrid direction from reinforcement learning to evolution"
  ),
  caption: "Methods to experiment role for training."
)

The non-training baselines are:
#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Method*], [*Role in the experiment*]
    ),
    $"Random walk "$, $"Lower sanity check"$,
    $"Greedy Manhattan"$, $"Simple heuristic baseline"$,
    $"BFS shortest-path oracle"$, $"Diagnostic upper reference"$,
  ),
  caption: "Methods to experiment role for non-training baselines."
)

The random walk is characterized by choosing actions uniformly but at random. It shows what chance-level behavior looks like. The Greedy Manhattan baseline uses a simple geometric rule: it tries to reduce Manhattan distance to the goal. Manhattan distance is the number of vertical and horizontal moves between a pair of two cells by also ignoring walls. An example, the Manhattan distance between `(2, 3)` and `(5, 8)` is `|5 - 2| + |8 - 3| = 8`. This heuristic may work in open spaces, though it may get stuck in dead ends because it does not account for walls.

The random walk is evaluated using `20` rollouts per maze with fixed seeds. The Greedy Manhattan baseline is also deterministic once the seeded tie-break rule has been fixed. BFS is treated differently from the other methods. Similarly it is not a learning algorithm and should not be presented as a fair competitor. We deem it an oracle used to confirm that the maze is indeed solvable and to provide the shortest possible valid path length. It is evaluated once using the same movement, reward, and step-counting semantics as the other methods. If the BFS policy fails on an accepted maze, the correct conclusion is not that BFS performed badly. The correct conclusion is that there exists an error in the given maze generation, path reconstruction, or possibly evaluation.

== Fairness budget

The fairness budget is measured in environment steps. One environment step is one attempted action alongside also the resulting transition:

```text
(state, action, reward, next_state)
```

This includes valid moves, wall collisions, and boundary collisions. Counting environment steps is important since Q-Learning and Genetic Algorithms will use the maze differently. Q-Learning updates its table after individual actions taken. Oppositely, a Genetic Algorithm evaluates whole policies by rolling them out in the environment. Just wall-clock time alone would be a poor primary fairness measurement because two algorithms could possibly have different implementation overheads even when they receive the same number of attempts in the maze.

Each trained run receives a total budget of `150 000` environment steps. With five trained methods, nine mazes, and two run seeds per method and maze, the trained budget is:

```text
5 methods * 9 mazes * 2 seeds * 150,000 steps
= 13 500 000 environment steps
```

The hybrids divide the same total budget into two phases:

```text
50 000 steps for phase 1
100 000 steps for phase 2
150 000 total steps
```

For `GA -> Q-Learning`, the first `50 000` steps are used by the shaped GA and the remaining `100,000` steps are used by Q-Learning. As for `Q-Learning -> GA`, the first `50,000` steps are used by Q-Learning and then the remaining `100,000` steps are used by the shaped GA instead.

We record checkpoints at:

```text
50 000 steps
100 000 steps
150 000 steps
```

The `50 000` step checkpoint is especially important for the hybrid methods because it is the handoff point between the first and second phase. Recording performance at this moment makes it possible to ask whether the second phase improved on what it received.

== Q-Learning

Q-Learning is a reinforcement learning algorithm. Reinforcement learning studies how an agent can learn by interacting with an environment and receiving rewards per interactions. In this scope, the agent is the maze-solving policy, the environment is the grid maze, and the rewards are the numerical signals as described above.

The Q-Learning method stores a table of values:

```text
Q[state, action]
```

So for each value, it estimates how good it is to take a particular action in some given state. A state is just the agent's current cell. An action is one of `up`, `right`, `down`, or `left`. Since a `15x15` grid has at most 225 cells and each cell has four possible actions, the full table therefore has at most:

```text
225 * 4 = 900 values
```

This is commonly referred to as tabular Q-Learning because the value estimates are stored directly in a table rather than in a neural network or another function approximator for example.

After the agent first takes an action, observes a reward, then reaches a next state, it will finally update Q-value that was used through the following function:

```text
Q(s, a) = Q(s, a) + alpha * (r + gamma * max_a Q(s', a) - Q(s, a))
```

Here, `s` is the current state, `a` is the chosen action, `r` is the reward, and `s'` is the next state. The parameter `alpha` is the learning rate, which controls how strongly new information changes the table. The parameter `gamma` is the discount factor, which controls how much the algorithm weighs future rewards against more immediate rewards. The term `max_a Q(s', a)` is the best value currently known for the next state.

The Q-Learning parameters are:
#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Parameter*], [*Value*]
    ),
    $"Learning rate" alpha$, $0.1$,
    $"Discount factor" gamma$, $0.99$,
    $"Starting exploration rate" epsilon_"start"$, $1.0$,
    $"Exploration decay" epsilon_"decay"$, $0.995$,
    $"Minimum exploration rate" min_epsilon$,
    $0.05$
  ),
  caption: "Parameter values for Q-Learning."
)

So during training, Q-Learning will use epsilon-greedy action selection. By doing that it means that the agent usually chooses the action with the highest current Q-value, but sometimes chooses a random action in order to explore. The exploration probability is called $epsilon$. At the beginning, $epsilon = 1.0$, so the agent explores heavily. Then after each episode, epsilon will gradually decay:

```text
epsilon = max(min_epsilon, epsilon * epsilon_decay)
```

By doing this, it will have the effect of gradually shifting the method from exploration to exploitation. Exploration means trying random actions to gather data. Exploitation on the other hand instead refers to utilizing the best action currently known.

Final evaluation is performed with $epsilon = 0$. This means no random exploration is allowed during final testing, thus ensuring determinism. The final policy chooses greedily from the learned Q-table, by also falling back on a deterministic tie-break rule if several actions should have equal value.

== Genetic Algorithms

A Genetic Algorithm is an evolutionary search method. The idea is that instead of learning values from individual actions, it maintains a population of candidate solutions. Each candidate is evaluated, better candidates are more likely to be selected. Finally new candidates are produced by combining and mutating existing the ones.

In this experiment, we consider each Genetic Algorithm individual as a complete deterministic maze policy:

```text
policy[state] = action
```

The policy stores one action for every reachable free non-goal cell. The goal cell does not need an action because the episode ends when the agent reaches it. If `K` reachable non-goal cells are encoded, the direct search space has size:

$4^K$

This grows very quickly. For example, if there are 150 encoded cells, there are $4^150$ possible policies. A Genetic Algorithm does not check all of them. It samples and improves a population over time.

The @ga parameters are:
#figure(
  table(
  columns: (auto, auto),
  inset: 4pt,
  align: horizon,
  table.header(
    [*Parameter*], [*Value*]
  ),
    "Population size", $20$,
    "Selection method", "Tournament selection",
    "Tournament size", $3$,
    "Crossover method", "Uniform crossover",
    "Mutation method", "Random action mutation",
    "Mutation rate", "1 / chromosome_length",
    "Elitism", "Keep the best 1 individual"
  ),
  caption: "Parameter values for GA."
)

Tournament selection means that a small group of candidates is sampled, then the best candidate in that group is chosen as the parent. Additionally uniform crossover is defined as that a child policy is built by choosing each gene from one of two parents. Mutation randomly changes some actions. Elitism refers to that the best individual is passed onto the next generation so that the best known solution wont be  accidentally lost in the process.

Two standalone GA variants are tested.

Reward-only GA will only use the environment reward as its fitness:

```text
fitness = total episode reward
```

Fitness is the score that the GA tries to maximize. Reward-only GA is intentionally simple by nature. The idea is show how much can be achieved when evolution is guided only by simple metrics namely success, step penalties, and collision penalties.

Shaped GA will on the contrary side be using additional progress data:

$"fitness" = R_"env"+ 2 * (D_"start" - D_"final")+ 5 * (D_"start" - D_"closest")- 0.5 * "repeat"_"count"-10 * "loop"_"detected"$

$R_"env"$ is the total reward from the shared reward function. $D_"start"$ is the Manhattan distance from the start to the goal. $D_"final"$ is the Manhattan distance from the final cell to the goal. $D_"closest"$ is the closest Manhattan distance reached during the rollout. $"repeat"_"count"$ counts repeated non-goal states, including wall collisions. $"loop"_"detected"$ is $1$ if the deterministic policy enters a cycle and $0$ otherwise.

The shaped fitness gives the GA partial credit for moving closer to the goal, even if it should not solve the maze itself. This can be useful since many poor policies may all fail under the reward-only score, making it hard for the GA to distinguish between "bad but promising" and "bad with no progress".

And the final evaluation of a GA policy uses the clean environment reward alongside with the task metrics, but not the shaped fitness. This distinction is important mainly due to shaping is a training aid, but not the final definition of success.

== Loop detection

Deterministic policies can enter loops. Phrased simply, a loop occurs when the policy returns to the same decision situation and will therefore repeat the same behavior. This is detected by tracking visited `(state, action)` pairs during a rollout. If the same pair appears twice before the goal is reached, then we consider the policy to be in a deterministic cycle.

We use loop detection for two main reasons. Firstly, it actually provides a useful diagnostic metric: a method that often produces looping final policies has not learned a stable solution, even if it sometimes encountered the goal during training. Secondly, it may lead to reduced runtime. For example if a deterministic loop is detected, then the implementation may be able to terminate the rollout early. However, to make sure fairness is not neglected, the rollout is scored and charged as if it had continued until the episode cap is reached. Crucially, this will prevent a looping policy from receiving an fictitious speed advantage.

== Hybrid method 1: Genetic Algorithms to Q-Learning

The first hybrid tests whether evolution can give Q-Learning a useful starting point. Intuitively, a GA may discover a rough path or useful partial behavior, even if it does not learn an ideal policy. Q-Learning could then instead start with this bias rather than with a completely neutral table.

Recall the budget is:

```text
50 000 steps shaped GA
100 000 steps Q-Learning
150 000 total steps
```

The procedure would then be:

1. Run the shaped GA for `50 000` environment steps.
2. Select the best evolved policy.
3. Roll out that policy once without mutation or crossover.
4. Record the first action taken in each visited non-goal state.
5. Initialize the Q-table using only those visited state-action pairs.
6. Continue training with Q-Learning for `100,000` environment steps.

Only the trajectory actually visited by the GA policy is transferred into the Q-table. If $V_"GA"$ is the set of visited non-goal states and $a_"GA"(s)$ is the first action taken by the GA in state `s`, then:

$
Q(s, a_"GA"(s)) = b "for each" s in V_"GA"
$

All other Q-values remain `0`. The bias value is:

```text
b = 5
```

This should make the GA's suggested actions initially more attractive to Q-Learning without forcing Q-Learning to keep them. The hybrid Q-Learning phase uses the same learning rate and discount factor as standalone Q-Learning, but instead it starts with lower exploration and a higher exploitation:

#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Parameter*], [*Value*]
    ),
    $alpha$, $0.1$,
    $gamma$, $0.99$,
    $epsilon_"hybrid_start"$, $0.2$,
    $epsilon_"decay"$, $0.995$,
    $min_epsilon$, $0.05$,
  ),
  caption: "Parameter values for GA to Q-Learning."
)

The possible advantage is faster learning should GA provide useful early structure. The possible disadvantage is harmful bias if the GA policy points Q-Learning toward possibly poor actions.

== Hybrid method 2: Q-Learning to Genetic Algorithms

The second hybrid tests whether Q-Learning can give the GA a stronger initial population. The intuition is that Q-Learning may learn useful local action preferences in the first phase. Subsequently, GA could then search around this learned policy instead of beginning entirely from random policies.

The budget is:

```text
50 000 steps Q-Learning
100 000 steps shaped GA
150 000 total steps
```

The procedure is:

1. Run Q-Learning for `50 000` environment steps.
2. Extract a greedy deterministic policy from the Q-table.
3. Seed the GA population with the Q-derived policy.
4. Continue with the shaped GA for `100 000` environment steps.
5. Final-evaluate the best evolved individual as a fixed deterministic policy.

Here policy extraction refers to choosing the highest-valued action in each reachable non-goal state. If several actions have equal Q-values, then we fallback to the deterministic tie-break rule is used.

The initial GA population has size `20`:

#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Population component*], [*Count*]
    ),
    "Exact Q-derived policy", $1$,
    "Mutated Q-derived policies", $9$,
    "Random policies", $10$
  ),
  caption: "Hand-off policies for Q-Learning to GA."
)
The mutated Q-derived policies are produced by applying random action mutation independently per gene with mutation rate `1 / chromosome_length`. The idea is to keep some information from Q-Learning whilst still preserving population diversity. Diversity is essential since a GA can perform poorly if too many individuals are nearly identical, especially if or when the initial policy is flawed.

We could consider the possible advantage that GA starts from a more informed population. The possible disadvantage is that a poor Q-derived policy may reduce useful exploration should it have too much influence on the starting population.

== Tie-breaking and randomness

Of course several algorithms can face ties. One such example is Q-Learning may assign equal values to multiple actions in a state, this is especially prone to happen early in training. A greedy heuristic may also find several actions that reduce Manhattan distance equally.

Using a fixed global tie-break order such as always preferring `up`, then `right`, then `down`, then `left` can introduce directional bias. This is especially relevant as every maze uses the same start and goal positions. To reduce this bias, ties are therefore instead resolved through seeding per-state deterministic shuffle of:

```text
up, right, down, left
```

In other words, the tie-breaking order can differ between states, but it is still essentially reproducible when the same seed is used. The experiment records the run seed, maze seed, tie-break seed, and tie-break rule.

More so, randomness is handled through repeated seeds. Each trained method is run twice on each final maze, using separate run seeds. This will give a small but useful view of variance without making the experiment too large for the scope. If pilot runtime is comfortably low, an optional third seed may be added, but the core design is to use two.

== Evaluation metrics

The primary metrics are chosen to answer two questions: whether a method solves the maze, and how efficiently it does so.

The main metrics are:

#figure(
  table(
    columns: (auto, auto),
    inset: 4pt,
    align: horizon,
    table.header(
      [*Metric*], [*Definition and purpose*]
    ),
    "Final success rate", "Whether the final deterministic policy reaches the goal",
    "Steps to first solution", "How many environment steps were used before the method first reached the goal during",
    "Final reward", "Total reward received by the final policy",
    "Final path length", "Number of steps taken by a successful final policy",
    "Path optimality ratio", `final_path_length / optimal_path_length`,
    "Path excess", `final_path_length - optimal_path_length`,
    "Failure-aware path score", "max_steps_per_episode + 1 for failed final evaluations",
    "Training success count", "Number of training episodes or rollouts that reached the goal",
    "Final loop detection rate", "Frequency of deterministic loops during final evaluation",
    "Wall-clock training time", "Practical runtime cost"
  ),
  caption: "Benchmarked metrics."
)
Path optimality ratio will compare the final path to the BFS shortest path. For example a ratio of `1.0` means the final policy found a shortest path. Another example would be the ratio of `1.2` which mean the final path was 20% longer than optimal. This metric is only meaningful for successful final evaluations, since a failed policy has no complete path to compare.

Though failure-aware path score handles that limitation. Failed final evaluations receive:

```text
max_steps_per_episode + 1
```

This should prevent rare successful runs from making a method look better than it actually is. For example, if a method solves one maze with a short route but fails most other mazes, successful-only path quality could look good while overall reliability is poor. The failure-aware score keeps failure visible in the route-quality analysis.

Steps to first solution and final success are reported together. This distinction  does matter as a method may reach the goal during exploratory training but still fail in the end when it is evaluated as a deterministic final policy. In such a case, the method has found useful reward signal but has not consolidated it into a stable policy.

For the hybrid methods, additional handoff metrics are recorded at the `50 000` step transfer point:

- `handoff_success`
- `handoff_reward`
- `handoff_path_length`
- `handoff_optimality_ratio`

These metrics will make it possible to compare the first phase with the final policy. For example, if `GA -> Q-Learning` has a weak handoff but strong final performance, the Q-Learning phase may have repaired or refined the GA's suggestion. Should the handoff be strong but the final policy be worse, then the second phase may have disrupted useful behavior.

== Reporting and aggregation

Result will be grouped after algorithm and wall density. For each algorithm and difficulty level, the report presents:

- Success count out of total runs.
- Training success count, when applicable.
- Median steps to first solution.
- Median final reward.
- Median path optimality ratio on successful runs.
- Median failure-aware path score.
- Final loop-detected count.
- Median wall-clock training time.

Medians are utilized since small experimental runs can contain outliers. For example, one unlucky seed may enter a long loop or fail badly. The median should give a more stable description of typical performance than the mean in such cases.

For the BFS oracle, the report presents oracle success count and oracle path length compared with the recorded `optimal_path_length`. Any mismatch is treated as an implementation or maze-validation error rather than as an experimental result.

Recommended plots include:

- Success rate by checkpoint.
- Median steps to first solution by algorithm.
- Final path optimality ratio for successful runs.
- Failure-aware path score by wall density.
- Training success count versus final success count.
- Handoff-to-final improvement for both hybrids.
- Wall-clock time by algorithm.

The core analysis emphasizes clear counts, medians, and plots rather than heavy statistical testing. The experiment contains only nine final mazes and two seeds per method and maze. Thus the results should be interpreted as controlled empirical evidence and not as a large statistical benchmark.

== Pilot study and feasibility controls

Before the full experiment, a pilot run is performed using:

```text
1 maze
1 run seed
all trained methods
150 000 steps per trained method
```

The pilot will have two main purposes. Firstly, it estimates runtime for the full experiment. Then, it will check whether the learning setup is feasible before spending time on all final mazes.

The pilot must therefore satisfy the following sanity checks:

- The BFS oracle must solve the pilot maze exactly.
- At least one learned method should produce a successful final deterministic policy, or Q-Learning should show multiple training successes and improving checkpoints.

If Q-Learning should reach the goal during training but then fail in the final greedy evaluation, treat it as a policy-consolidation problem. It must not immediately be interpreted as evidence that hybrid methods are ineffective.

If the estimated runtime is under `14` minutes, the full core plan is used and a third run seed may be considered if quality diagnostics are already satisfactory. If the estimated runtime is between `14` and `20` minutes, the full core plan is used without optional extensions. If the estimated runtime is over `20` minutes, the design is reduced in a fixed order:

1. Reduce trained runs to `100 000` steps.
2. Use hybrid splits of `33 000 + 67 000`.
3. If still too slow, reduce to `75 000` steps with splits of `25 000 + 50 000`.
4. If still too slow, reduce to two mazes per wall density.
5. If still too slow, move the reward-only GA to a diagnostic appendix.
6. Only if necessary, reduce to one run seed per maze for a preliminary result.

The two hybrid directions are preserved for as long as possible as we have to recall that the main research question in fact depends on comparing them.

If the full experiment produces zero final successes for all learned methods, the result is treated as a feasibility failure rather than as evidence about hybrid usefulness. The first step is to verify that the BFS oracle still solves every final maze exactly. Should the oracle succeed, then development diagnostics are performed on separate development mazes. Additionally the smallest stabilizing adjustment is chosen before repeating final reporting.

== Development checks

Final test mazes are not used for tuning. That is important as tuning on the same mazes used for final reporting would make the results look more reliable than they really are. Instead, a small development set is used before the final experiment:

```text
2 development mazes
1 medium maze
1 hard maze
```

These development mazes are only used to check whether the algorithms can learn under the chosen settings and whether obvious stability problems will occur. Permitted development checks include comparing Q-Learning epsilon decay values of `0.995` and `0.990`, inspecting Q-Learning checkpoints at `100 000` and `150 000` steps, counting greedy-policy loops, comparing shaped-GA loop penalties of `0` and `10`, and comparing `GA -> Q-Learning` Q-bias values of `1` and `5`.

If `150 000` steps are not enough for any learned method to produce a stable final policy on the development mazes, two defensible paths remain. The first is to keep the `150,000` step core design and report the result explicitly as a hard-budget feasibility failure. The second is to promote a larger stabilizing budget to the revised core design for all trained methods and hybrids. What must not be done is to silently increase the budget for only one algorithm in the final comparison. That would lead to breaking the fairness budget.

== Validity considerations

Internal validity concerns whether the experiment actually measures the effect it claims to measure. The primary internal validity risk is unfair comparison between algorithms. This is addressed through using environment steps as the primary budget, that is applying the same reward function to all methods, using the same final mazes, and applying the same episode cap on each maze. The BFS oracle also checks that accepted mazes are solvable and that shortest path lengths are indeed recorded correctly.

Another internal validity risk is randomness. Maze generation, exploratory action selection, GA mutation, GA crossover, and tie-breaking can all affect results. The experiment controls this by recording seeds and by repeating each trained method twice per maze. The repeated seeds do not remove randomness, but they make it visible.

Construct validity regards if the chosen metrics reflect the intended concepts. Final success rate measures reliability. Steps to first solution measures learning speed. Path optimality ratio measures route quality among successes. Failure-aware path score keeps failures from being hidden by successful-only metrics. Wall-clock time measures practical cost, but it is kept separate from the environment-step budget since implementation overhead is different from learning opportunity.

External validity instead concerns how far the conclusions can be generalized. This experiment uses deterministic `15x15` grid mazes with fixed start and goal locations. The results should thus ideally be interpreted within that setting. A result showing no hybrid benefit in this small tabular setting would not prove that hybrid reinforcement learning and evolutionary methods are useless in larger, stochastic, continuous, or partially observable domains. And similarly, a hybrid advantage here would not prove that the same advantage holds in real robotics or large-scale navigation. The contribution is a controlled comparison in a clearly defined maze environment.

== Reproducibility

Our experiment records one raw result row per algorithm, maze, run seed, and checkpoint. Important fields include:

- Maze id and maze seed.
- Maze size.
- Target wall density and accepted wall percentage.
- Reachable-cell percentage.
- Optimal path length.
- Rollout cap.
- Algorithm name.
- Run seed and tie-break seed.
- Checkpoint step.
- Checkpoint success, reward, path length, and loop detection.
- Handoff metrics for hybrids.
- Wall-clock training time.
- Q-Learning episodes and training successes, when applicable.
- GA evaluations, generations, and training successes, when applicable.
- Chromosome length, when applicable.
- Hybrid direction and budget split, when applicable.
- Q-initialization bias `b`, when applicable.
- Q-derived population mix, when applicable.
- Final success, reward, path length, optimality ratio, path excess, failure-aware score, and loop detection.
- Oracle path length and oracle success, when applicable.

The final test maze layouts, development maze layouts, random seeds, and chosen hyperparameters are also saved. These records are essential for reproducibility. A reader should be able to understand not only which method performed best, but also which maze, seed, budget, and parameter settings derived each result.

== Methodological limitations

The experiment is intentionally small enough to be practical and feasible. This makes the design easier to inspect and subsequently also to allow for reproducibility. However, it also limits the strength of broad claims. The number of mazes and seeds is modest, so results must be interpreted carefully. The purpose is to identify meaningful performance patterns under controlled conditions, not to produce a definitive benchmark for all maze-solving algorithms in a general fashion.

Another notable limitation is the use of tabular Q-Learning. Because the maze is only `15x15`, Q-Learning has at most 900 state-action values to estimate. This may make the reinforcement learning baseline very strong. If Q-Learning reaches at least `95%` final success, achieves a median path optimality ratio at or below `1.05`, and stabilizes before `50 000` environment steps, the experiment should be interpreted as having a ceiling effect. In such case, the appropriate conclusion would be that hybridization did not demonstrate a benefit in this trivial tabular setting, one may not draw the conclusion that that hybrid approaches are inherently generally ineffective.

The shaped GA also introduces a methodological trade-off. Reward shaping could make evolutionary search more effective, although it adds human-designed guidance based on Manhattan distance and loop penalties. This is acceptable because shaped GA is reported separately from reward-only GA. That being said, final success is always evaluated using task metrics rather than shaped fitness, so the final comparison remains tied to actual maze-solving performance.

Finally, the experiment treats wall-clock time as a secondary metric. This is methodologically deliberate because the main fairness budget is environment interaction. Although, practical runtime still matters. A method that performs slightly better but takes much longer may be less attractive in practice. For that reason, wall-clock time is reported alongside learning but also final-policy metrics.

== Summary of the methodological design

The methodology is designed to primarily answer whether hybridization helps maze-solving under a limited and fair training budget. All trained methods are compared on the same accepted mazes, with the same reward function, the same episode caps, and the same total number of environment steps. Q-Learning represents tabular reinforcement learning. Reward-only and shaped Genetic Algorithms represent evolutionary policy search. The two hybrids test whether transferring from evolution to reinforcement learning differs from transferring from reinforcement learning to evolution, that is does order matter as per the research question.

The key methodological principle is that success should be judged from several metrics: whether the final policy reaches the goal, how quickly the method first found a solution during training, how close successful routes are to the BFS shortest path, whether failures are visible in the aggregate metrics, how often final policies loop, and how much runtime the method requires. This should make the experiment more capable of potentially identifying not only which method wins, but also the reason as to why it wins or why it fails, and whether the added complexity of hybridization is properly justified in a meaningful way,.

