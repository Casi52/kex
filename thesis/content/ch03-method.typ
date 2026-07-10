#import "../setup.typ": *

= Methodology and Implementation

As we discussed in the research question, our primary intent is to demystify whether hybriding Q-Learning and @ga can outperform their original counterparts. This project's methodology thus consisted of conducting a controlled simulation experiment.

Due to our methodology and implementation being substantially close to one another, this is chapter entails both methodology and implementation. Firstly, the conceptual and theoretical level of chosen methodology followed by implementation details.

Further more, this chapter is structured by firstly explaining the setting and environment. Subsequently, the exact methods are explained how they were used in said setting and environment. We believe this to be the best logical structure to provide a comprehensible methodology and implementation but also allow for reproducibility.

== Environment
The experiment was conducted on 15x15 discrete axis-aligned mazes, in total a maze will contain $15^2 = 225$ cells. By convention zero-indexing was used to index cells. For any cell $(r,c)$, $r$ denotes horizontal row and $c$ denotes vertical column. The start cell is always $(0,0)$ and the goal cell is $(14,14)$. By convention, rows and cells are counted from zero: $(0,0)$ becomes the upper-left corner whilst $(14,14)$ becomes the lower-right corner.

=== Cell Types
There were four cell types defined:
- Empty: The agent can pass through this cell.
- Start: The agent starts at this cell and can pass through this cell. 
- Wall: The agent cannot pass through this cell.
- Goal: The agent's goal is to find this cell.

=== Step
A single step is considered one of following actions: `up`, `right`, `down` or `left` which moves the agent north, east, south or west. A step will be consumed even if the agent takes an invalid action: moves into a wall cell or outside of the maze. 

=== Episode
Here is a good time to explain what an episode (or in the case of @ga is called a rollout) is. The short answer is a single attempt to solve a maze. This implies an episode in our case always starts at the start cell.

An episode ends as defined by either consuming the maximum amount of steps for a single given episode, or if the agent reaches the goal cell within said episode.

The maximum number of steps per episode is chosen for each maze:

$min(450, max(150, 4 * "optimal path length"))$

Exactly how the optimal path length is calculated is discussed further down. The lower and upper bounds are shared across all simulation instances. 

=== Reward Function
The environment used a reward function defined as:
- `+100`: goal cell reached.
- `-5`: a step that moves the agent into a wall cell or outside of the maze.
- `-1`: a step that reaches any passthrough cell, granted its not the goal cell.

This function was used both during training and for final evaluation.

=== Policy
A policy is a tactic or strategy for the agent to take a certain action. Two kinds of policies were used: deterministic and indeterministic. A deterministic policy ensures given that the agent is on some cell, the agent will always take the same action when moving from that particular cell to the next one. Contrary, indeterminstic policies may include randomness when selecting what action to take. 

== Generation
Mazes were randomly generated under premises such as different wall densities and ensuraning of solvability. 

=== Wall Densities
An attempt was made to generalize the setting by providing different difficulties in the form of wall density. However, this is not a perfect difficulty-metric. A maze with few walls can still contain misleading corridors, and a maze with many walls can still contain a direct route. For that reason, the experiment also records the shortest valid path length and the percentage of free cells reachable from the start cell.

Three different wall densities were used at 35%, 25% and 15%. Wall density is the approximate fraction of wall cells.

Ideally, wall density can be seen as tied to shortest path length:
- 15%: 35-55
- 25%: 56-85
- 35%: 86-120

=== Solvability
Mazes were enforced the following criteria to be accepted for simulations:
- A path from the start to goal cell must exist.
- The start cell and goal cell must be passthrough.
- 80% of cells are reachable from the start cell.
- The shortest path from the start cell to the to the goal cell must be between 35 and 120 actions of passthrough cells.

Further more, a @bfs algorithm was used to verify solvability for a given maze. It first explores all positions at distance 1, then all positions at distance 2 and so on. The @bfs algorithm was used to verify acceptance criteria of a maze, but also to record the optimal and shortest valid path length for mazes.

More over, @bfs will determine the shortest optimal path which is what the maximum number of steps per episode relies on.

== Simulation
The conducted simulations were running on the same budget with different methods, some methods served as a diagnostic baseline whilst other methods are crucial to answer the research question.

=== Budget
Every conducted simulation instance ran on a budget of steps, 150 000 steps to be specific. For hybrid simulations, the training phase is given 50 000 steps thus the evaluation phase is allocated the remaining 100 000 steps.

Checkpoints for every conducted simulation instance were recorded to collect metrics. Three checkpoints: 50 000, 100 000 and 150 000 steps. The exact metrics are specified further down.

There are:
- $5$ methods.
- $5$ seeds per maze.
- $7 #sym.times 3 = 21$ mazes, accounting $7$ per density.

This results in a total amount of steps being 78 750 000.

=== Loop Detection
Deterministic policies run into the risk of ending in a loop. This was addressed through tracking state action pairs, and if the same pair appear more than once then a loop was identified. 

The episode can be early terminated if loops were identified, though that given episode would be penalized as if its hit the maximum allowed steps per episode.

More so loop detection is interesting as it may imply a given method is unstable where it sometimes succeeds during training but fails during final evaluation.

=== Tie-break Ruling
Tie-breaks happen when a policy finds two or more actions for a given state equally rewarding. This was addressed with a per-state deterministic shuffle of: `up`, `right`, `down` and `left`.

== Methods

The experiment put its primary emphasis on simulating the two stated hybrids. These hybrid simulations both consisted of an initialization phase followed by a handoff phase:
- @ga #sym.arrow Q-Learning
- Q-Learning #sym.arrow @ga

To compare, simulations on just @ga and Q-Learning were conducted as well:
- Shaped @ga.
- Reward-only @ga.
- Tabular Q-Learning.

=== Tabular Q-Learning

We let the grid maze be our basis for the tabular Q-Learning algorithm. Each cell is mapped to a state (they're equivalent). The Q-value is thus given by `Q[cell, action]`. The agent thus maintained a total of $15^2 #sym.times 4 = 900$ Q-values. The Q-table can be seen as the policy in the case of Q-Learning.

The Q-table was updated through the following function:

$Q("S", "A") #sym.arrow.l Q("S", "A") + #sym.alpha (r + #sym.gamma #sym.times max_"A" [Q("S"',"A")] - Q("S","A"))$\
_Note: the alternation between normal and squared parenthesis is to increase nested readability._

- S: denotes the current cell.
- A: denotes the chosen action.
- #sym.alpha: denotes learning rate, that is how strongly new information changed the table.
- #sym.gamma: denotes discount factor, that is how much the algorithm weights future rewards against immediate rewards.
- $max_A [Q("S"',"A")]$: denotes the best value currently known for the next cell.

For solo Q-Learning, the following parameters were used:
- $#sym.alpha$: 0.1
- $#sym.gamma$: 0.99
- $#sym.epsilon _"start"$: 1.0
- $#sym.epsilon _"decay"$: 0.995
- $#sym.epsilon _"min"$: 0.05

$#sym.epsilon$ denotes exploration probability. During training, Q-Learning will use epsilon-greedy action selection. In other words the agent will usually take the action with the highest current Q-value, though sometimes take a random action to explore; the Q-table becomes an indeterministic policy. In the start, $#sym.epsilon = 1$. After each episode:

$#sym.epsilon = max(#sym.epsilon _"min", #sym.epsilon #sym.times #sym.epsilon _"decay")$.

First Q-Learning is in exploration, then it narrows down to exploitation. For evaluation, $#sym.epsilon = 0$, which makes the policy deterministic. Further more, the aforementioned established tie-break rules will be used if two or more actions have the same Q-value for a given cell.

=== Genetic Algorithm
Recall that @ga is an evolutionary search method. The idea is that instead of learning values from individual actions, a population of candidate solutions was maintained. Each candidate was evaluated, better candidates were more likely to be selected. Finally new candidates were produced by combining and mutating the existing ones.

Each @ga individual was considered as a complete deterministic maze policy.

The policy stores one action for every reachable free non-goal cell. The goal cell does not need an action because the episode ends when the agent reaches it. If `K` reachable non-goal cells are encoded, the direct search space has size:

$4^K$

This grows very quickly. For example, if there are 150 encoded cells, there are $4^150$ possible policies. A Genetic Algorithm does not check all of them. It samples and improves a population over time.

For @ga, the following parameters were used:
- $"Population size"$: 20
- $"Selection method"$: Tournament selection.
- $"Tournament size"$: 3
- $"Crossover method"$: Uniform crossover.
- $"Mutation method"$: Random action mutation.
- $"Mutation rate"$: Reciprocal of the chromosome length.
- $"Elitism"$: Keep the best 1 individual.

Tournament selection means that a small group of candidates is sampled, then the best candidate in that group is chosen as the parent. Uniform crossover is defined as that a child policy is built by choosing each gene from one of two parents. Mutation randomly changes some actions. Elitism refers to that the best individual is passed onto the next generation so that the best known solution wont be accidentally lost in the process.

Two standalone @ga variants are tested: Reward-only @ga and Shaped @ga.

==== Reward-only
Fitness is the score that the @ga tries to maximize. Reward-only @ga is simple by nature. The idea is show how much can be achieved when evolution is guided only by simple metrics namely success, step penalties, and collision penalties.

Reward-only @ga used only the environment reward as its fitness:

$
"fitness" = "total episode reward"
$

==== Shaped

Shaped @ga on the contrary side used additional progress data:

$"fitness" = R_"env"+ 2  (D_"start" - D_"final")+ 5  (D_"start" - D_"closest")- 0.5 #sym.times "repeat"_"count"-10 #sym.times "loop"_"detected"$

- $R_"env"$: the total reward from the shared reward function.
- $D_"start"$: the Manhattan distance from the start to the goal. 
- $D_"final"$: the Manhattan distance from the final cell to the goal. 
- $D_"closest"$: the closest Manhattan distance reached during the rollout. 
- $"repeat"_"count"$: counts repeated non-goal states, including wall collisions.
- $"loop"_"detected"$: is $1$ if the deterministic policy enters a cycle and $0$ otherwise.

The shaped fitness gives the @ga partial credit for moving closer to the goal, even if it should not solve the maze itself. This can be useful since many poor policies may all fail under the reward-only score, making it hard for the @ga to distinguish between "bad but promising" and "bad with no progress".

The shaped fitness was used during training but not during final evaluation. 

Shaped @ga was the algorithm used in both hybrid methods.

=== Genetic Algorithm #sym.arrow Q-Learning

The first hybrid tested whether evolution can give Q-Learning a useful starting point. Intuitively, a GA could discover a rough path or useful partial behavior, even if it would not learn an ideal policy. Q-Learning could then instead start with this bias rather than with a completely neutral table.

Recall the budget is:

```text
50 000 steps Shaped GA
100 000 steps Q-Learning
150 000 total steps
```

The procedure was:

1. Ran the Shaped @ga for `50 000` environment steps.
2. Selected the best evolved policy.
3. Rolled out that policy once without mutation or crossover.
4. Recorded the first action taken in each visited non-goal state.
5. Initialized the Q-table using only those visited state-action pairs.
6. Continued training with Q-Learning for `100 000` environment steps.

Only the trajectory actually visited by the @ga policy was transferred into the Q-table. If $V_"GA"$ is the set of visited non-goal states and $a_"GA"(s)$ is the first action taken by the @ga in state `s`, then:

$
Q(s, a_"GA"(s)) = b "for each" s in V_"GA"
$

All other Q-values remain `0`. The bias value is:

$"b" = 5$


This should make the GA's suggested actions initially more attractive to Q-Learning without forcing Q-Learning to keep them. The hybrid Q-Learning phase used the same learning rate and discount factor as standalone Q-Learning, but instead it started with lower exploration and a higher exploitation:

- $#sym.alpha$: 0.1
- $#sym.gamma$: 0.99
- $#sym.epsilon _"start"$: 0.2
- $#sym.epsilon _"decay"$: 0.995
- $#sym.epsilon _"min"$: 0.05

The possible advantage is faster learning should @ga provide a useful early policy. The possible disadvantage is harmful bias if the @ga policy points Q-Learning toward possibly poor actions.

=== Q-Learning #sym.arrow Genetic Algorithm
The second hybrid tested whether Q-Learning could have given the @ga a stronger initial population. The intuition is that Q-Learning may have learnt useful local action preferences in the first phase. Subsequently, @ga could then search around this learned policy instead of beginning entirely from random policies.

The budget is:

```text
50 000 steps Q-Learning
100 000 steps Shaped GA
150 000 total steps
```

The procedure was:

1. Run Q-Learning for `50 000` environment steps.
2. Extracted a greedy deterministic policy from the Q-table.
3. Seeded the @ga population with the Q-derived policy.
4. Continued with the Shaped @ga for `100 000` environment steps.
5. Final-evaluate the best evolved individual as a fixed deterministic policy.

Here policy extraction refers to choosing the highest-valued action in each reachable non-goal state. If several actions have equal Q-values, then we fallback to the deterministic tie-break rule.

The initial @ga population size was `20`:

- *Exact Q-derived policy*: 1
- *Mutated Q-derived policies*: 9
- *Random policies*: 10

The mutated Q-derived policies were produced by applying random action mutation independently per gene with mutation rate `1/chromosome_length` same as standalone Reward-only @ga and Shaped @ga. 

The idea is to keep some information from Q-Learning whilst still preserving population diversity. Diversity is essential since a @ga can perform poorly if too many individuals are nearly identical, especially if or when the initial policy is flawed.

We could consider the possible advantage that @ga starts from a more informed population. The possible disadvantage is that a poor Q-derived policy may reduce useful exploration should it have too much influence on the starting population.

== Non-training Baseline Methods
The aforementioned methods are relevant with respect to the research question. However, three more methods were used as a diagnostic baseline but not directly to combat the research question:
- Random Walk: Lower sanity check.
- Greedy Manhattan: Simple heuristic baseline.
- BFS: Diagnostic upper reference.

=== Random Walk
Random walk will uniformly choose a random action. It used 20 rollouts per maze on final evaluation. The idea was to show chance-level behavior.

=== Greedy Manhattan
Greedy Manhattan makes an attempt to solve the maze through reducing the Manhattan distance, which is defined as the amount of horizontal and vertical steps between two cells. For example, the Manhattan distance between $(2, 5)$ and $(5, 8)$ is $6 = |5 - 2| + |8 - 5|$. 

== Benchmarks
- *Final success rate*: Whether the final deterministic policy reaches the goal.
- *Steps to first solution*:  How many environment steps were used before the method first reached the goal during.
- *Final reward*: Total reward received by the final policy.
- *Final path length*: Number of steps taken by a successful final policy.
- *Path optimality ratio*: Final path length divided by optimal path length.
- *Path excess*: Final path length subtracted by optimal path length.
- *Failure-aware path score*: If final evaluations are failed, then one number over maximum steps per episode is the score, else its just the maximum steps per episode.
- *Training success count*: Number of training episodes or rollouts that reached the goal.
- *Final loop detection rate*: Frequency of deterministic loops during final evaluation.
- *Wall-clock training time*: Practical runtime cost.

Path optimality ratio compares to the BFS path length. It should be said this metric is useful for successful policies. Failure-aware score considers such limitation where it measures maximum steps per episode, however on a failed evaluation it becomes the one added to the upper bound. This should prevent rare successful runs from making a method look better than it actually is. For example, if a method solves one maze with a short route but fails most other mazes, successful-only path quality could look good while overall reliability is poor. The failure-aware score keeps failure visible in the route-quality analysis.

Steps to first solution and final success are reported together. This distinction does matter as a method may reach the goal during exploratory training but still fail in the end when it is evaluated as a deterministic final policy. In such a case, the method has found useful reward signal but has not consolidated it into a stable policy.

For the hybrid methods, additional handoff metrics are recorded at the `50 000` step transfer point:

- $"Handoff success"$.
- $"Handoff reward"$.
- $"Handoff path_length"$.
- $"Handoff optimality_ratio"$.

These metrics will make it possible to compare the first phase with the final policy. For example, if @ga #sym.arrow Q-Learning has a weak handoff but strong final performance, the Q-Learning phase may have repaired or refined the @ga's suggestion. Should the handoff be strong but the final policy be worse, then the second phase may have disrupted useful behavior.

== Design Rationale
This section provides reasoning regarding decisions made in the methodology.

=== Reproducibility
Our experiment records one raw result row per algorithm, maze, run seed, and checkpoint. Important fields include:

- Maze id and maze seed.
- Maze size.
- Target wall density and accepted wall percentage.
- Reachable-cell percentage.
- Optimal path length.
- Episode cap.
- Algorithm name.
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
- BFS path length and BFS success, when applicable.

=== Validity Considerations
Internal validity concerns whether the experiment actually measures the effect it claims to measure. The primary internal validity risk is unfair comparison between algorithms. This is addressed through using environment steps as the primary budget, that is applying the same reward function to all methods, using the same final mazes, and applying the same episode cap on each maze. The BFS also checks that accepted mazes are solvable and that shortest path lengths are indeed recorded correctly.

Another internal validity risk is randomness. Maze generation, exploratory action selection, GA mutation, GA crossover, and tie-breaking can all affect results. The experiment controls this by recording seeds and by repeating each trained method twice per maze. The repeated seeds do not remove randomness, but they make it visible.

Construct validity regards if the chosen metrics reflect the intended concepts. Final success rate measures reliability. Steps to first solution measures learning speed. Path optimality ratio measures route quality among successes. Failure-aware path score keeps failures from being hidden by successful-only metrics. Wall-clock time measures practical cost, but it is kept separate from the environment-step budget since implementation overhead is different from learning opportunity.

External validity instead concerns how far the conclusions can be generalized. This experiment uses deterministic `15x15` grid mazes with fixed start and goal locations. The results should thus ideally be interpreted within that setting. A result showing no hybrid benefit in this small tabular setting would not prove that hybrid reinforcement learning and evolutionary methods are useless in larger, stochastic, continuous, or partially observable domains. And similarly, a hybrid advantage here would not prove that the same advantage holds in real robotics or large-scale navigation. The contribution is a controlled comparison in a clearly defined maze environment.

=== Limitations
The experiment is intentionally small enough to be practical and feasible. This makes the design easier to inspect and subsequently also to allow for reproducibility. However, it also limits the strength of broad claims. The number of mazes and seeds is modest, so results must be interpreted carefully. The purpose is to identify meaningful performance patterns under controlled conditions, not to produce a definitive benchmark for all maze-solving algorithms in a general fashion.

Another notable limitation is the use of tabular Q-Learning. Because the maze is only `15x15`, Q-Learning has at most 900 state-action values to estimate. This may make the reinforcement learning baseline very strong. If Q-Learning reaches at least `95%` final success, achieves a median path optimality ratio at or below `1.05`, and stabilizes before `50 000` environment steps, the experiment should be interpreted as having a ceiling effect. In such case, the appropriate conclusion would be that hybridization did not demonstrate a benefit in this trivial tabular setting, one may not draw the conclusion that that hybrid approaches are inherently generally ineffective.

The Shaped @ga also introduces a methodological trade-off. Reward shaping could make evolutionary search more effective, although it adds human-designed guidance based on Manhattan distance and loop penalties. This is acceptable because shaped GA is reported separately from reward-only GA. That being said, final success is always evaluated using task metrics rather than shaped fitness, so the final comparison remains tied to actual maze-solving performance.

Finally, the experiment treats wall-clock time as a secondary metric. This is intentional because the main fairness budget is environment interaction. Although, practical runtime still matters. A method that performs slightly better but takes much longer may be less attractive in practice. For that reason, wall-clock time is reported alongside learning but also final-policy metrics.

== Implementation Details
The system was implemented through the following execution pipeline:
`parameters/config` -> `maze generation` -> `method execution` -> `CSV logging` -> `analysis/report artifacts`.

Configuration is stored in YAML profiles rather than scattered through the code.

The main software file components were separated into:
- `maze.py`
- `env.py`
- `evaluation.py`
- `q_learning.py`
- `ga.py`
- `algorithms.py`
- `orchestrator.py`
- `analysis.py`

The implementation separates the simulation rules from the learning algorithms and separates both from the experiment runner. This reduces the risk that method-specific code accidentally changes the environment or evaluation procedure.

=== Programming Language, Tools, Libraries and Versions
For this project, Python version 3.12 was used. All simulations were executed on the CPU: AMD Ryzen 9 5950X 16-Core Processor on Windows operating system.

Several packages were used:
- `pandas` v2.2: A data-analysis library for working with table-like data, especially CSV files and grouped statistics. 

  For our project it is used to read experiment results, group runs by algorithm/density, compute summary tables, and write analysis CSV files.

- `PyYAML` v6.0: A YAML parser for loading human-readable configuration files. 

  For our project is is used to read parameter configurations. 

- `typer` v0.12: A library for building command-line interfaces from Python functions and type hints. 

  Used to build CLI commands such as generate-mazes, run, analyze, and report.

- `rich` v13.7: A terminal-output library for formatted and colored console text. 

  Used to make CLI output clearer when printing paths, validation messages, and run status.
  
- `matplotlib` v3.8: A plotting library for generating charts and figures.

  Used to create result figures such as success-rate plots, runtime comparisons, path-quality charts, and handoff-improvement plots.

- `jinja2`: v3.1:	A templating engine for generating text files from templates and data.

  User to render the Markdown experiment report from analysis artifacts.

- `pytest`: v8.2: A testing framework for writing and running automated Python tests.

  Used to run the test suite for environment rules, maze generation, Q-Learning, GA behavior, hybrids, integration, and analysis output.
  
- `hypothesis`: v6.100:	A property-based testing library that can generate many randomized test cases automatically.

  Declared for advanced testing support, though the current tests mainly use standard `pytest` cases.
  
- `ruff`: v0.5: A fast Python linter and formatter.

  Used to check code style and maintain consistent formatting.

The build-system used:
- `setuptools` v69: A standard Python packaging tool.

- `wheels`: A packaging format and build helper for Python distributions.

  Allows the project to be built as an installable wheel package.

=== Random Generators
To generate random numbers, Python's random.Random random generator were used. This generator is based on the Mersenne Twister generator. It was used for:
- Maze candidate generation.
- Random-walk action selection.
- Q-Learning epsilon-greedy exploration.
- GA population initialization, tournament selection, crossover, and mutation.
- Deterministic tie-breaking after hashing the state and tie-break seed.

=== Automated Testing
The implementation was validated using automated tests and internal consistency checks.

The environment tests verify exact reward semantics for movement, collision, and goal-reaching. Maze tests verify BFS path length, shortest-path reconstruction, rollout caps, acceptance rules, reachability thresholds, and shortest-path binning.

Algorithm tests check Q-Learning tie-breaking, Q-table initialization, GA chromosome structure, shaped fitness calculation, mutation behavior, GA training counters, and hybrid handoff behavior.

Integration tests validate that the experiment runner produces the expected result-row structure, refuses stale or invalid maze manifests, and records oracle results correctly. Analysis tests verify that summary tables, checkpoint summaries, handoff summaries, oracle summaries, and figures are generated from raw results.

The BFS oracle also acts as a scientific validation mechanism. If the oracle cannot solve an accepted maze, or if its path does not match the recorded optimal path length, the implementation raises an error instead of allowing invalid results into the experiment.
