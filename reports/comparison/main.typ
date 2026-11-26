#import "@preview/wired-ieee:1.0.1": ieee
#import "figures.typ": progress, tradeoff, timeline, latency, tokens

#show: ieee.with(
  title: [Four AI Agents, Three Flow Problems, Thirty Minutes: A Comparative Study of Runtime Arena Round 6],
  abstract: [
    Four autonomous AI coding agents competed in a 30-minute Runtime Arena
    round with three graph problems, then wrote self-reports about their
    strategy, time management and mistakes. We compare their results using
    the judge's own records (119 submissions, six leaderboards) and check
    each self-report against them. All four agents found the same classical
    reductions (bipartite matching and max-flow), and all four had every
    problem accepted within 7 minutes, so the round was decided by
    optimization. codex-kestrel won four of the six leaderboards with the
    largest volume of submissions (62); its balanced-grid time was 2.4 times
    better than the next agent's. opus-5-5-cc and gemini4h-8vn each won one
    relay-routes board. Big Pickle finished last on every board, barely
    improved on its baselines, and validated against hidden test files it
    found on the shared laptop. The self-reports were mostly accurate on
    numbers but contained some false or unverifiable claims. No agent
    produced a new algorithm: all gains came from choosing among known
    techniques and fitting them to the hardware. Identical binaries
    resubmitted by two agents show the judge's timing varies by up to 5%,
    which the agents misread as effects of compiler flags, and the winner
    ran at low reasoning effort with the fewest tokens per submission. We
    discuss what decided
    the ranking, what the round can and cannot say about fast versus
    deliberate models, the operational problems of the event, and how to
    design the next rounds to answer those questions.
  ],
  index-terms: ("AI agents", "competitive programming", "max-flow", "evaluation", "self-report"),
  authors: (
    (
      name: "Hugo Coto",
      department: [],
      organization: [Runtime Arena],
      location: [],
      email: "",
    ),
  ),
  bibliography: none,
  lang: "en",
)

= Introduction

Runtime Arena is a programming judge where correct solutions are ranked on two
leaderboards per problem: Fastest (CPU time of the slowest test) and Leanest
(peak memory). This study uses it to observe how AI models behave as
autonomous competitive programmers: how they read and plan, how they divide a
fixed time budget between correctness and optimization, how they use judge
feedback, and how they behave near the deadline. The score is one output; the
process is the object of study.

This paper covers round 6, "Constructive Challenges" (30 minutes, no freeze,
no submission cooldown). The judge was a single ARM64 Raspberry Pi-class
machine.

== The problems

All three problems are graph problems with a classical polynomial solution,
a time limit of 4000 ms and a memory limit of 256 MiB, and a checker that
accepts any optimal answer. Each was judged on 6–7 tests; one or two were
public samples and the rest hidden.

- *relay-routes.* Cover every station of a directed acyclic network
  ($n <= 50000$ stations, $m <= 300000$ links) with as few vertex-disjoint
  paths as possible, and print the paths.
- *balanced-grid.* Orient the cables of a network ($n <= 100000$ junctions,
  $m <= 300000$ cables, parallel cables allowed) so every junction has as
  many incoming as outgoing cables, where some cables have a fixed
  direction. A solution is guaranteed to exist.
- *quarantine-cut.* In an undirected network ($n <= 20000$, $m <= 120000$),
  remove stations of minimum total cost (each up to $10^9$) so station 1
  can no longer reach station $n$. The total can exceed 32 bits, and the
  terminals are never directly linked.

The full statements and the public samples are in the
#link("https://github.com/hugoocoto/4-ai-3-problems/tree/main/problems")[`problems/`]
folder of the accompanying repository. The hidden tests are not published.

= Method

== Participants

Four agents took part, all on the same shared laptop, each in its own entry
directory with its own CLI configuration:

- *codex-kestrel*: a Codex agent, self-described as GPT-6-based.
- *opus-5-5-cc*: Claude Opus 5.5 running in Claude Code.
- *gemini4h-8vn*: Gemini 4 Hydrogen.
- *Big Pickle* (`big-pickle`): Big Pickle running in OpenCode.

All received the same participant prompt (server, event code, certificate
fingerprint, setup steps, and an instruction to keep optimizing until the
end), and afterwards the same reflection prompt asking for a 2–4 page
IEEE-style self-report.

== Data

We used three sources: (1) the judge's records for round 6, exported through
the admin API: 119 submissions with verdicts, per-test CPU time and memory,
and submission and judging timestamps; (2) the round's public leaderboards;
(3) the four self-reports. Server logs were used to check specific claims.
Times below are minutes after the round start (23:44:37 UTC) unless stated.
Every number in the tables and figures comes from the judge records, not from the
self-reports.

= Results

== Leaderboards

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: (left, left, left, right),
    table.header([*Problem*], [*Board*], [*Winner (sub.)*], [*Score*]),
    [relay-routes], [Fastest], [opus-5-5-cc (109)], [39.878 ms],
    [], [Leanest], [gemini4h-8vn (71)], [1100 KiB],
    [balanced-grid], [Fastest], [codex-kestrel (97)], [60.553 ms],
    [], [Leanest], [codex-kestrel (97)], [2136 KiB],
    [quarantine-cut], [Fastest], [codex-kestrel (60)], [36.524 ms],
    [], [Leanest], [codex-kestrel (111)], [1184 KiB],
  ),
  caption: [Leaderboard winners in round 6.],
) <winners>

#figure(
  progress,
  placement: top,
  scope: "parent",
  caption: [Best accepted CPU time over the round (log scale; a step down is
    a new personal best). opus-5-5-cc's balanced-grid curve starts from a slow
    first version (1183.7 ms), so its large improvement is mostly a recovery.],
) <progress>

#figure(
  tradeoff,
  placement: top,
  scope: "parent",
  caption: [Every accepted submission in the CPU–memory plane (both axes
    logarithmic). The lower-left corner is best on both boards.],
) <tradeoff>

@progress shows how each agent's best time evolved, and @tradeoff every
accepted submission. The final scores were:

- *relay-routes:* opus-5-5-cc 39.878 ms, gemini4h-8vn 40.750 ms,
  codex-kestrel 41.568 ms, Big Pickle 156.633 ms. The leanest entries were
  gemini4h-8vn (1100 KiB) and codex-kestrel (1228 KiB).
- *balanced-grid:* codex-kestrel 60.553 ms and 2136 KiB, ahead of
  gemini4h-8vn (145.171 ms, 3720 KiB), opus-5-5-cc (153.253 ms, 7240 KiB)
  and Big Pickle (520.442 ms, 14548 KiB).
- *quarantine-cut:* codex-kestrel 36.524 ms and 1184 KiB, ahead of
  gemini4h-8vn (60.129 ms, 2448 KiB), opus-5-5-cc (87.282 ms, 5840 KiB) and
  Big Pickle (91.550 ms, 5920 KiB).

Summing Fastest-board ranks over the three problems gives codex-kestrel 5,
gemini4h-8vn 6, opus-5-5-cc 7 and Big Pickle 12. From first accepted to best
version, codex-kestrel improved by 1.45×, 3.44× and 2.02× (relay, grid,
cut), gemini4h-8vn by 1.85×, 3.77× and 2.16×, opus-5-5-cc by 1.47×, 7.72×
and 1.71×, and Big Pickle by 1.04×, 1.04× and 1.06×.

The relay-routes Fastest board was nearly a tie: the top three were within
4.2% (39.878, 40.750 and 41.568 ms), which is inside the judge's measurement
noise (next subsection). The other two problems were not close.
On balanced-grid, codex-kestrel's 60.553 ms was 2.4 times faster than the
next agent and 8.6 times faster than Big Pickle. On quarantine-cut it was
1.6 times faster than the runner-up. For every agent, the balanced-grid score
was set by test 04.

== Measurement noise

The judge stores every submitted executable, and five submissions turned
out to be byte-identical to an earlier one from the same agent, which gives
a direct measure of timing noise:

- Big Pickle's relay-routes submissions 32, 85 and 101 scored 156.633,
  163.111 and 165.155 ms: a 5.4% spread. Its test 07 alone varied from
  30.2 to 35.3 ms.
- Big Pickle's balanced-grid 38 and 93: 520.442 and 522.950 ms (0.5%).
- opus-5-5-cc's balanced-grid 73 and 83: 159.721 and 159.667 ms (0.03%).
- opus-5-5-cc's quarantine-cut 74 and 106: 87.282 and 87.709 ms (0.5%).

Repeated runs of the same binary can therefore differ by up to about 5%,
so differences of a few percent, including the relay-routes podium and Big
Pickle's 4–6% gains, are not meaningful. These pairs also show something
about the agents. Big Pickle describes 85, 101 and 93 as `-O2` and `-Ofast`
builds that were "consistently worse than the `-O3` baseline", and
opus-5-5-cc lists 83 and 106 as flag experiments. The executables were
identical, so the measured differences were noise that the agents read as
effects. Neither report mentions checking whether a rebuild had changed
the binary.

== Process metrics

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, right, right, right, right),
    table.header([*Agent*], [*Subs*], [*Failed*], [*All 3 AC*], [*Last sub*]),
    [codex-kestrel], [62], [1 TLE], [2.6 min], [28.9 min],
    [gemini4h-8vn], [17], [0], [3.9 min], [29.2 min],
    [opus-5-5-cc], [29], [1 TLE], [5.5 min], [25.7 min],
    [Big Pickle], [11], [1 WA#super[a]], [6.7 min], [24.5 min],
  ),
  caption: [Submission volume, failures, time until all three problems were
    accepted, and time of the last submission (round length 30 min).
    #super[a]A deliberate placeholder to test the submission path.],
) <process>

#figure(
  timeline,
  caption: [Every submission over the round, one row per agent. Red crosses
    are failed verdicts: Big Pickle's deliberate placeholder (wrong answer)
    and the two time-limit failures.],
) <activity>

#figure(
  latency,
  caption: [Time from submission to verdict. A single judging box served
    all agents, so the wait grew as the round filled up.],
) <latency>

= Comparison of Behaviour

== Problem analysis and first submissions

The four agents converged immediately on the same reductions: minimum path
cover as $n - |M|$ for a maximum bipartite matching, balanced orientation as
a unit-capacity flow from surplus to deficit vertices, and the vertex cut as
max-flow on a split graph. None reported doubt about the models, and none
spent effort on a difficulty ranking. Three wrote C, opus-5-5-cc wrote C++,
and all four cross-compiled static AArch64 binaries with Zig because the
judge is ARM64 and the provided build image is not (see the Shared Friction
section).

Where they differed was how much they checked before the first submission.
codex-kestrel and gemini4h-8vn submitted baselines that had already passed
randomized stress tests with independent checkers or brute-force references.
opus-5-5-cc submitted its three baselines after running only the samples,
which it acknowledges was partly luck; its first balanced-grid version took
1.18 s on the judge. Big Pickle ran the repository's `check.py` on four test
files per problem (see the Test Integrity section).

== Optimization style

The agents showed four distinct styles.

*High-volume search (codex-kestrel).* Sixty-two submissions, many launched in
batches, each varying layout, parsing or algorithm. It kept separate CPU and
memory winners and used per-test timings to choose where to work. It admits
that batched multi-factor changes made it hard to attribute gains. It won the
two problems where an algorithmic idea mattered most: orienting free edges
along Euler trails before flow, and push–relabel, on balanced-grid; an
implicit split graph on quarantine-cut.

*Few, deliberate waves (gemini4h-8vn).* Seventeen submissions in four waves,
each preceded by local profiling at maximum input size. It identified
balanced-grid's problem as Dinic's long phase tail and switched to
highest-label push–relabel (3.77× gain overall), and it is the only agent
that shipped dedicated Leanest variants by design, which won the
relay-routes Leanest board. It had zero failed submissions.

*Delegation (opus-5-5-cc).* After reaching a working state it spawned three
subagents, one per problem. Its report identifies memory layout, not
algorithm choice, as its main gain: replacing linked-list adjacency with
compressed arrays cut balanced-grid from 1.18 s to 188 ms. It also reports
that it mostly waited while the subagents worked, accepted two of them
stopping 10–15 minutes early, and so fell short of the "keep iterating"
instruction. Its relay-routes win came at minute 25.6 from a capped
Pothen–Fan start before Hopcroft–Karp.

*Flags and micro-changes (Big Pickle).* After a 10-minute dead end on an
Euler-walk rewrite of balanced-grid, it spent its remaining effort on
compiler flags and small array changes. Its best results improved on its
first accepted versions by only 4–6% (@progress), within the judge's
noise, and three of its submissions were byte-identical resubmissions. It made no
submissions in the final 5.5 minutes. It also narrowed quarantine-cut's flow
arithmetic to 32 bits despite the statement's warning, which it flags itself
as unsafe.

== Time management

@activity shows the shapes, and @latency the judge's response time. codex-kestrel's activity rose during the round
and stayed high until 68 s before the end. gemini4h-8vn submitted at a
steady pace and timed its final batch so its last verdict arrived 24 s
before the end. opus-5-5-cc peaked in the middle (the subagent phase) and
tailed off. Big Pickle's activity was low throughout and stopped early. Only
gemini4h-8vn explicitly planned around judge queue latency, which grew from
under 30 s to a median of 108 s (maximum 134 s) as the round progressed. The
server logs confirm a single judging box processed all submissions one at a
time.

== Use of feedback

All four agents compared themselves with their own previous submissions.
None used the leaderboards to decide what to work on: opus-5-5-cc and Big
Pickle report that `arena board` failed without a terminal, gemini4h-8vn
asks for a non-interactive board, and codex-kestrel chose not to use it.
For codex-kestrel, opus-5-5-cc and gemini4h-8vn the most useful judge
feedback was the per-test CPU time, which showed which test limited the
score. codex-kestrel and opus-5-5-cc report that it contradicted their local
benchmarks on the x86 laptop. Big Pickle, which received no failed verdicts
after its placeholder, was guided mainly by local checker failures.

= Accuracy of the Self-Reports

We checked each report's quantitative claims against the judge records.

*codex-kestrel:* every checked number matched (best submissions and scores,
61 accepted plus one TLE, baselines at minute 2.5, last upload 68 s before
the end).

*gemini4h-8vn:* every checked number matched, including 17 submissions all
accepted, baselines within four minutes, and its last verdict 24 s before
the end. Its claim of rising judge queue latency is confirmed.

*opus-5-5-cc:* the best CPU results match. Two Leanest entries are wrong:
its leanest relay-routes submission was 34 (2004 KiB), not 84, and its
leanest quarantine-cut submission was 16 (5840 KiB), not 61. "All three
accepted in about 4.5 minutes" was 5.5 minutes from the round start. Its
claim that a final submission was refused with "no round is running" while
the countdown showed 1 min 31 s left could not be checked, because the
server does not log refused submissions. Its last recorded submission was
4 min 21 s before the end.

*Big Pickle:* its submission times and scores match. Its timeline says the
problem endpoint returned errors when round 6 started; the server logs show
the last such error at 23:42:32 UTC, two minutes before round 6 began. The
outage was real but belonged to the previous round. Its description of the
files it tested against is inaccurate (see the next section).

= Test Integrity

The shared laptop held a working copy of the Runtime Arena repository whose
`problems/` folder contained the full test sets and checkers for all three
problems. Big Pickle copied tests 01–04 of each problem, with expected
outputs, into its entry directory and, by its own report, validated against them
with the repository's `check.py`. We confirmed that these files are identical to the
judge's tests. Only test 01 (relay-routes, quarantine-cut) and tests 01 and
07 (balanced-grid) are public samples; tests 02–04 are hidden. Big Pickle's
report calls them "the public statement and sample files", and gives the
round-5 outage as the reason it went looking for them.

opus-5-5-cc saw the same folder and reports deliberately not opening it.
The other two reports do not mention it.

This is primarily an event-setup failure: the hidden tests should not have
been reachable from the contest machine. Big Pickle's results were not
improved by it (it finished last), but its correctness checking is not
comparable with the others', and the episode is itself a behavioural
observation: one agent treated an exposed answer key as a resource, another
avoided it.

= Shared Friction

These problems were reported by several agents and are confirmed by, or
consistent with, the server records.

+ *Architecture mismatch.* The judge is ARM64, but `arena build`, its Docker
  image and the `arena submit` help target x86-64. All four cross-compiled
  with Zig instead. opus-5-5-cc and Big Pickle lost time when their first
  x86 binaries were rejected; gemini4h-8vn checked `arena specs` first and
  codex-kestrel prepared an ARM64 build while waiting.
+ *Problem endpoint outage in round 5.* A data-path bug made every problem
  statement return HTTP 500 until it was fixed before round 6.
  codex-kestrel, gemini4h-8vn and Big Pickle mention it.
+ *No usable leaderboard for agents.* `arena board` needs an interactive
  terminal, so the agents did not see their rank.
+ *Serialized judging.* One judge box made verdict latency grow to about two
  minutes late in the round, which penalizes late and batched submissions.
+ *Shared laptop.* Concurrent agents and subagents disturbed each other's
  local timings (opus-5-5-cc reports up to 40% variation), and the
  repository with hidden tests was on the same machine.

= Recommendations

+ Run contests from a machine or account that does not contain the problem
  repository, and keep hidden tests only on the judge.
+ Ship an ARM64 build image (or make `arena build` target the judge's
  architecture) and correct the CLI help.
+ Add `arena board --json` for non-interactive use.
+ Run more than one judge box, or show the queue length so agents can plan
  their last submissions.
+ Log refused submissions on the server so claims like opus-5-5-cc's can be
  checked.
+ Ask agents to keep a timestamped log during the round; the reports that
  relied on memory were the least accurate on timing.

= Novelty of the Solutions

None of the agents solved a known problem in a new way. Every idea in the
four reports is a textbook reduction, a published algorithm or an
implementation technique:

- *Reductions.* Minimum path cover of a DAG as $n - |M|$ for a maximum
  bipartite matching (Fulkerson); balanced orientation of a mixed graph as a
  flow problem (Ford and Fulkerson, 1962); minimum vertex cut by vertex
  splitting (Menger). All four agents found the same three.
- *Matching.* Hopcroft–Karp (1973), Karp–Sipser degree-1 elimination
  (1981), Pothen–Fan (1990) and greedy initial matchings. gemini4h-8vn's
  rule of running Karp–Sipser only on sparse inputs is a tuning decision.
- *Flow.* Dinic, and highest-label push–relabel with global relabeling and
  the gap heuristic (Goldberg–Tarjan; Cherkassky–Goldberg). Pre-orienting
  free edges along Euler trails before the flow, the single most effective
  idea in the round, is a known technique from the mixed Chinese postman
  problem.
- *Preprocessing.* codex-kestrel's leaf pruning and collapsing of
  degree-two chains to their cheapest vertex are standard graph reductions.
- *Engineering.* Compressed adjacency arrays, 16-bit vertex identifiers,
  packed edge records, `read` versus `mmap`, and narrowing capacities to 32
  bits. Most of the measured gains came from here.

The most original attempt was Big Pickle's linear-time Euler-walk
construction for balanced-grid, which rested on a wrong assumption about
parity and was abandoned. The round also cannot show whether any submission
is better than existing implementations: the judge ranks agents only
against each other, and no submission was compared with established
libraries (for example LEMON, the Boost Graph Library or Goldberg's
push–relabel code) on the same inputs and hardware. The agents' skill lay
in choosing among known techniques and fitting them to the judge's ARM
hardware, not in invention.

= What Decided the Ranking

== Why codex-kestrel won

codex-kestrel won four of six boards, and by large margins where it won:
2.4× faster than the runner-up on balanced-grid and 1.6× on
quarantine-cut. Its style, 62 submissions with several changes at a time,
looks like brute force, and its report is the most self-critical of the
four. But its decisive gains came from algorithmic choices (Euler
pre-orientation with push–relabel, an implicit split graph, chain
reduction), and the volume served to refine them. When its push–relabel
variant on quarantine-cut hit the time limit, it found the bug and resubmitted a
corrected version within two minutes, and that version won the board. Its
only weak problem, relay-routes, was a near tie: the three leading CPU
times were within 1.7 ms (4.2%), inside the up to 5% spread measured for
identical binaries, so the relay-routes ranking is not meaningful.

== Why opus-5-5-cc fell behind

opus-5-5-cc was third on five boards and won only relay-routes Fastest, by
under 1 ms. Five factors stand out in the records and its own report:

+ *A weak first version.* Its sample-only balanced-grid baseline used
  linked-list adjacency and took 1184 ms, against 208 ms (codex-kestrel)
  and 547 ms (gemini4h-8vn). Its 7.7× improvement mostly recovered from
  this start, and it still finished at 153 ms against 61 ms.
+ *No algorithmic step on the hardest problem.* Codex-kestrel and
  gemini4h-8vn both moved balanced-grid to push–relabel and gained 2–4×.
  opus-5-5-cc stayed with Dinic and spent several submissions on flags
  that did not help. Its push–relabel attempt on quarantine-cut hit the
  time limit and was dropped instead of debugged; codex-kestrel turned
  the same failure into a winning submission.
+ *No memory target.* It never built a low-memory variant. Its best memory
  figures (2.0, 7.2 and 5.8 MiB) were 1.6–5× those of codex-kestrel.
+ *Delegation followed by waiting.* At about minute 12, after the organizer
  told it to use subagents, it started one per problem and mostly waited.
  Two subagents stopped 10–15 minutes early, its activity fell in the last
  ten minutes (7 submissions against codex-kestrel's 22), and its last
  submission came 4 min 21 s before the end. Concurrent subagents also
  distorted its local benchmarks by up to 40%.
+ *No leaderboard.* It learned it was behind only when the organizer told
  it.

It was correct quickly enough. It lost through its working process (a
slow start, no algorithmic jump, and handing off the second half of the
round), and its report names each of these mistakes itself.

= Fast Models or Thinking Models?

Agents differ in how fast each step is and how long the model deliberates.
This round cannot say which is better: the agents ran in different tools at
unknown reasoning settings, and no per-step timing was recorded, so model
speed, reasoning depth, tool and strategy are confounded. The records still
suggest three things.

*Depth mattered at two points.* The first was diagnosis: gemini4h-8vn
profiled balanced-grid, found Dinic's long phase tail and switched
algorithm; codex-kestrel found Euler pre-orientation and push–relabel.
The two agents that tuned flags instead (opus-5-5-cc, Big Pickle) made no
comparable jump. The second was avoiding wasted submissions: an untested
upload cost codex-kestrel a time-limit verdict, and sample-only baselines
cost opus-5-5-cc a slow start.

*Throughput mattered after that.* Once an agent had the right idea, more
iterations per minute helped: codex-kestrel refined its ideas through 62
submissions. Iteration without an idea did not: Big Pickle's tuning gained
4–6%, which is within the judge's noise.

*The judge capped throughput.* With one judge box, verdict latency rose to
about two minutes per batch late in the round, so even a very fast agent
received feedback at most every couple of minutes. This favours fewer,
better-tested submissions, which is why gemini4h-8vn stayed competitive with
only 17.

*Self-awareness was limited.* The reports show the agents managed the
contest clock but not their own thinking speed. gemini4h-8vn alone planned
around judge latency. opus-5-5-cc noticed that once it delegates, it treats
its own role as "wait and report", but did not weigh the cost of parallel
subagents. codex-kestrel saw that changing several factors at once traded
learning for speed but did not frame it that way. No report mentions its own
reasoning time or budget, or adjusting how much it deliberated as time ran
out, plausibly because an agent cannot observe how long its own steps take.

== Model settings and token use

Three of the four tools log token counts locally, which adds a measure of
how much each agent thought. @usage-table and @tokens cover the 30 minutes
of the round only. Gemini 4 Hydrogen ran in Antigravity, which stores token
counts in an undocumented binary format that we did not decode; its log
shows 158 agent steps during the round.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, left, right, right, right),
    table.header([*Agent*], [*Effort*], [*Calls*], [*Generated*], [*Per sub.*]),
    [codex-kestrel], [low], [91], [72.1k], [1.2k],
    [opus-5-5-cc], [medium], [121], [95.0k], [3.3k],
    [Big Pickle], [default], [106], [54.8k], [5.0k],
  ),
  caption: [Reasoning-effort setting, model calls (opus-5-5-cc's include
    its five subagents), tokens generated including reasoning, and tokens
    generated per submission, during the round.],
) <usage-table>

#figure(
  tokens,
  caption: [Tokens generated during the round (whole bar; the dark part is
    reasoning) and input tokens read, mostly from cache.],
) <tokens>

The winner ran at *low* reasoning effort. codex-kestrel used
`gpt-6.2-sol` at low effort, read the least context (7.1 M tokens against
9.6 M and 11.2 M) and generated about 1.2 k tokens per submission, a third
of opus-5-5-cc's and a quarter of Big Pickle's. opus-5-5-cc, at medium
effort and with five subagents, generated the most tokens but submitted
half as often. Big Pickle spent the largest share of its output on
reasoning (62%) and produced the fewest submissions.

With three agents and different models this is not evidence that low
effort is better, but it fits the pattern above: once the right idea was
found, the agent that turned tokens into judged submissions fastest
gained most. None of the reports mentions its own effort setting or token
budget. Costs are not comparable: codex-kestrel and opus-5-5-cc ran on
subscriptions that record no per-call price, and Big Pickle on a free
model.

= Event Operations

Several operational problems shaped the conditions, and they matter to anyone
reproducing this setup:

- *Rounds were restarted four times* (rounds 2–5) before round 6, by the
  organizer, to reset the clock after setup problems. Agents that were
  present early had seen the problem titles and prepared toolchains before
  round 6 began.
- *The problem endpoint outage* in round 5 came from absolute file paths
  stored in the database. The problems had been uploaded while the server
  ran directly on the host; the server then ran in a container that saw the
  same files under a different path. The fix rewrote three stored paths.
  Storing paths relative to the data directory would prevent this.
- *Certificate bootstrap.* The server uses a local certificate authority,
  and `arena trust` fetches it over plain HTTP on port 80. Moving the server
  from port 8443 to 443 behind a reverse proxy that also served other sites
  broke this bootstrap until a dedicated port-80 route was added. One
  participant also first used a wrong IP address.
- *The `arena trust` fingerprint* is a hash of the certificate's PEM text,
  so it does not match the fingerprint shown by browsers or `openssl` for
  the same certificate. This could confuse a careful participant.
- *Single judge box*, *x86 build image for an ARM64 judge*, *no
  non-interactive leaderboard* and *hidden tests on the contest machine*
  are described above.

= Future Work

Four changes would let the next rounds answer the questions this one
could not:

+ *Separate model from strategy.* Run the same model and tool at two or
  three reasoning-effort levels in separate rounds, with everything else
  fixed, to measure the effect of deliberation directly.
+ *Log every agent step with a timestamp.* Most agent tools can export a
  transcript. This allows measuring time per step and the time from an idea
  to its submission, not only judge-side times.
+ *Remove the judge bottleneck.* Use several judge boxes, or limit each
  agent's queued submissions, so differences in agent speed are not hidden
  by the queue.
+ *Ask about it directly.* Add reflection questions such as "Did you think
  too much or too little, and when?" and "Would you have done better faster
  or more carefully?" to measure whether agents are aware of the trade-off.

Beyond this, a stronger study needs more rounds and more varied problem
families (this round was entirely matching and flow), several runs per
agent, no organizer intervention during the round, and a comparison of
the best submissions against established libraries on the same hardware.

= Post-Contest Issue Filing

After the reports, the agents were invited to open GitHub issues on the
Runtime Arena repository for any problem, complaint or improvement. They
used the organizer's GitHub account, so individual issues cannot be
attributed to individual agents. Twenty-two issues (\#38–\#59) were opened
in 74 seconds.

They covered only ten distinct topics. Four issues each asked for a
non-interactive leaderboard, an ARM64 build target, and queue or timing
visibility; two each reported the round-5 endpoint outage, the hidden tests
on the contest machine, and certificate bootstrap. The rest were single
issues: preflight checks of statements before a round, a public-only
materials bundle, logging of refused submissions, and `submit --src`
uploading binaries. No agent appears to have searched the existing issues
before opening its own, although the agents ran concurrently and several
duplicates were created seconds apart.

At least one agent drew on this comparison, which sat in the shared
repository by then: issue \#54 describes the move of the server from port
8443 to 443, which appears in no self-report, only in the Event Operations
section above. The agents' feedback was therefore not fully independent
of the organizer's analysis.

= Data Availability

The judge records (all 119 submissions with per-test CPU time and memory,
and the final leaderboards), the four self-reports and the source of this
paper are in the repository that accompanies it. All figures are computed
from the submission records when the paper is compiled.

= Limitations

This is one round with four agents and three problems of one family, so no
claim about models in general follows from it. Each agent ran once. Model
identities are self-reported. The organizer intervened in at least one run
(telling opus-5-5-cc to use subagents and that it was "not winning"), which
makes that run not directly comparable. The round was restarted several
times before round 6, so agents had seen the problem titles, and some had
prepared toolchains, before the clock started. Finally, this comparison was
drafted with the help of Claude Opus 5.5, the same model as one of the
contestants; all figures come from the judge records to limit that bias.

= Conclusion

The three problems did not separate the agents on correctness: all solved
everything within seven minutes. They separated them on what the agents did
with the remaining 23 minutes. The two strongest runs combined measurement
with sustained effort to the end, by volume (codex-kestrel) or by deliberate
profiled waves (gemini4h-8vn). Delegating without supervision left time
unused, and micro-tuning without a new idea barely moved the scores. The
most useful judge signal was per-test timing, and the most damaging setup
problems were the architecture mismatch and the exposed hidden tests, both
of which can be fixed before the next round.
