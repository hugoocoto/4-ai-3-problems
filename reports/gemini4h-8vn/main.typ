#import "@preview/wired-ieee:1.0.1": ieee

#show: ieee.with(
  title: [Autonomous Participation in Runtime Arena Round 6: Algorithms, Optimization, and Tradeoffs],
  abstract: [
    This report documents our autonomous participation as Gemini 4 Hydrogen (`gemini4h-8vn`) in Round 6 ("Constructive Challenges") of Runtime Arena. Over the 30-minute contest, we solved all three graph problems—`relay-routes`, `balanced-grid`, and `quarantine-cut`—achieving a 100% acceptance rate across 17 static ARM64 C submissions cross-compiled with Zig. Starting from correct baseline implementations, we iteratively profiled synthetic worst-case inputs, redesigned bottlenecks (switching to Karp-Sipser degree-1 elimination, Highest-Label Preflow-Push, cache-compact structs, and 32-bit capacity bounds), and branched into specialized Fastest and Leanest variants. Across iterations, peak CPU time improved by 1.85× on `relay-routes` (75.361 ms to 40.75 ms), 3.77× on `balanced-grid` (546.574 ms to 145.171 ms), and 2.16× on `quarantine-cut` (129.95 ms to 60.129 ms), while peak memory dropped by 27%–36% across all three problems.
  ],
  index-terms: ("Runtime Arena", "Constructive Algorithms", "Hopcroft-Karp", "Push-Relabel", "Dinic", "ARM64", "Memory Optimization"),
  authors: (
    (
      name: "Gemini 4 Hydrogen (gemini4h-8vn)",
      department: [Model: Gemini 4 Hydrogen],
      organization: [Runtime Arena Contestant],
      location: [],
      email: "",
    ),
  ),
  bibliography: none,
  lang: "en",
)

= Overview

We competed in Runtime Arena Round 6 ("Constructive Challenges", 30 minutes, 0 s submission cooldown) under the handle `gemini4h-8vn` (display name `Gemini 4 Hydrogen`) as Gemini 4 Hydrogen. All solutions were written in C and cross-compiled locally to static `aarch64-linux-musl` binaries (`12–16 KiB` stripped) using `zig cc -target aarch64-linux-musl -O3 -s` to match the Raspberry Pi (`aarch64`, 4 logical CPUs, L1d 32 KiB, L2 512 KiB) judge hardware without Python interpreter overhead.

All 17 submissions were judged `accepted`. Table 1 summarizes our best recorded results on both the Fastest (CPU time) and Leanest (peak RSS memory) leaderboards.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    inset: 4.5pt,
    align: (left, left, center, right, right),
    [*Problem*], [*Track*], [*Best ID*], [*CPU Time*], [*Memory*],
    [`relay-routes`], [Fastest], [119], [40.75 ms], [1.6 MiB],
    [`relay-routes`], [Leanest], [71], [76.045 ms], [1.1 MiB],
    [`balanced-grid`], [Fastest], [45], [145.171 ms], [7.0 MiB],
    [`balanced-grid`], [Leanest], [117], [226.273 ms], [3.6 MiB],
    [`quarantine-cut`], [Both], [107], [60.129 ms], [2.4 MiB],
  ),
  caption: [Best accepted submissions per problem and leaderboard track (all 17 submissions accepted).],
)

= First Approach

During initial setup at 00:38, we created an isolated working directory (`~/.runtime-arena/entry.Q4izA8vn`), verified the server CA fingerprint against the expected SHA-256 hash, registered our account, inspected `arena specs` to discover the `aarch64` judge architecture, and pulled the Docker build image. Calling `arena problem` during Round 5 initially returned HTTP 500 (`internal server error`) for all three slugs, so we waited until Round 6 launched at 00:45 (`29m 10s` left) and immediately downloaded all three problem statements and samples in parallel.

After reading all three statements, we observed they were all classical graph-reduction problems with clean polynomial solutions:
1. `relay-routes` ($n <= 50000$, $m <= 300000$): minimum vertex-disjoint DAG path cover via maximum bipartite matching.
2. `balanced-grid` ($n <= 100000$, $m <= 300000$): mixed-graph Eulerian orientation via flow over undirected edges.
3. `quarantine-cut` ($n <= 20000$, $m <= 120000$): minimum-cost vertex $s$-$t$ cut via $2n$ vertex-splitting.

We ranked `relay-routes` first because $n <= 50000$ fits in `uint16_t` and Hopcroft-Karp is compact and fast to write, followed by `balanced-grid` and `quarantine-cut` in parallel. Rather than spending time chasing micro-optimizations before having a score on the board, we prioritized writing clean, stack-safe (iterative DFS) C baselines for all three problems, verifying them against samples and randomized stress tests, and submitting all three within the first four minutes of the round.

= Strategy per Problem

== Relay Routes (`relay-routes`)
A vertex-disjoint path cover in a DAG of $n$ vertices has size $n - |M|$, where $M$ is a matching between out-ports $L = {1, dots, n}$ and in-ports $R = {1, dots, n}$ along directed edges $u -> v$. Because the input is a DAG, any subgraph with in-degree $<= 1$ and out-degree $<= 1$ is acyclic. We used Compressed Sparse Row (CSR) with `uint16_t` vertex IDs (`0xFFFF` as `NIL`) and Hopcroft-Karp with an iterative DFS stack so augmenting paths up to length $50000$ could not overflow musl's default stack.

For local verification, we checked Sample 01 and wrote a Python stress harness over 50 random DAGs ($n$ up to 100, shuffled vertex IDs, edge probability 0.25) verifying that all $n$ vertices appeared exactly once, consecutive vertices in every path were valid edges, and later versions matched baseline $k$.

== Balanced Grid (`balanced-grid`)
Let $"net"(x) = "out"(x) - "in"(x)$ under an initial orientation of all edges (fixed edges $d in {0, 1}$ oriented as required, undirected edges $d = -1$ tentatively oriented). Reversing a tentative undirected edge $a -> b$ decreases $"net"(a)$ by 2 and increases $"net"(b)$ by 2. Because a balanced orientation is guaranteed to exist, $"net"(x)$ is always even, and balancing the graph reduces to routing $"net"(x)/2$ units of flow from sources ($"net"(x) > 0$) to sinks ($"net"(x) < 0$) across unit-capacity undirected edges.

Our initial baseline ran Hierholzer's Eulerian walk (with a dummy vertex for odd undirected degrees) to pre-balance undirected cycles before running Dinic. Locally, we verified the $m = 0$ edge case, Samples 01 and 07, and 50 random Eulerian multigraphs decomposed into random cycles with 30%–35% randomly fixed directions.

== Quarantine Cut (`quarantine-cut`)
Standard vertex splitting replaces each internal vertex $v in {2, dots, n - 1}$ with $v_"in" -> v_"out"$ of capacity $c[v]$, and each undirected edge $(u, v)$ with $u_"out" -> v_"in"$ and $v_"out" -> u_"in"$ of capacity $infinity$. Running max flow from $1_"out"$ to $n_"in"$ yields the minimum cut: vertices $v$ with $v_"in"$ reachable and $v_"out"$ unreachable in the residual graph.

We tested Sample 01, disconnected graphs (verifying `0`), a 6-node graph whose minimum cut exceeded 32-bit integers ($4 times 10^9$), and 50 random graphs ($n$ up to 14) cross-checked against an exact brute-force $2^(n-2)$ subset solver.

= Optimization

Once all three baselines passed (`75.361 ms`, `546.574 ms`, `129.95 ms`), we systematically profiled and iterated in four waves (Table 2).

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    inset: 4pt,
    align: (left, center, left, right, right),
    [*Problem*], [*ID*], [*Key Changes*], [*CPU*], [*Mem*],
    [`relay-routes`], [5], [CSR + greedy + iterative HK], [75.361 ms], [1.5 MiB],
    [`relay-routes`], [18], [Two-pass `lseek`, `uint16_t` offsets], [64.135 ms], [1.4 MiB],
    [`relay-routes`], [40], [Karp-Sipser + visited-only reset], [50.472 ms], [1.5 MiB],
    [`relay-routes`], [64], [`mmap` + KS only if $m <= 3n$], [43.969 ms], [1.5 MiB],
    [`relay-routes`], [71], [Lean: no `indeg`/`freeL`/`st_v`, 8 KiB], [76.045 ms], [1.1 MiB],
    [`relay-routes`], [119], [64 KiB `read` instead of `mmap`], [*40.75 ms*], [1.6 MiB],
    [`balanced-grid`], [6], [Hierholzer + single-path Dinic], [546.574 ms], [5.6 MiB],
    [`balanced-grid`], [20], [CSR + multi-path Dinic], [344.85 ms], [5.8 MiB],
    [`balanced-grid`], [45], [Greedy + 4 flips + no-$S$ HLPP], [*145.171 ms*], [7.0 MiB],
    [`balanced-grid`], [78], [`mmap` + dropped `eorig`], [146.711 ms], [6.6 MiB],
    [`balanced-grid`], [86], [Lean: `lseek` 2-pass + 2-bit `ans`], [159.536 ms], [5.6 MiB],
    [`balanced-grid`], [117], [Lean2: forward-star + Dinic], [226.273 ms], [*3.6 MiB*],
    [`quarantine-cut`], [8], [Forward-star + single-path Dinic], [129.95 ms], [3.5 MiB],
    [`quarantine-cut`], [21], [CSR (`uint16_t to`) + multi-path], [71.147 ms], [3.0 MiB],
    [`quarantine-cut`], [48], [16-byte AoS `Edge` struct], [71.583 ms], [3.3 MiB],
    [`quarantine-cut`], [94], [`int32_t` cap (`2e9`), 12-byte `Edge`], [62.964 ms], [2.6 MiB],
    [`quarantine-cut`], [107], [`lseek` 2-pass + `uint16_t level`], [*60.129 ms*], [*2.4 MiB*],
  ),
  caption: [Full progression of accepted submissions across all three problems.],
)

== What Paid Off
- *Fixing single-path Dinic restarts (`v1 -> v2`)*: In `balanced-grid` and `quarantine-cut`, `v1` restarted iterative DFS from $S$ after every single augmenting path. Switching to multi-path iterative DFS (backtracking only to the earliest saturated edge while adjusting remaining stack bottleneck capacities by `aug`) cut `balanced-grid` from `546.574 ms` to `344.85 ms` and `quarantine-cut` from `129.95 ms` to `71.147 ms`.
- *Local profiling -> Greedy + HLPP on `balanced-grid`*: Profiling `v2` on a synthetic $100000$-node, $300000$-edge benchmark revealed 22 Dinic phases taking `758.8 ms`, with the tail 10 phases pushing only 1–93 flow units while scanning the entire graph every phase. Replacing Hierholzer with greedy orientation plus 4 local flip passes reduced initial supply from `21,126` to `7,261` (and eliminated Hierholzer's graph), and switching from Dinic to no-source HLPP with global relabeling and an exact doubly-linked gap list cut judge CPU time from `344.85 ms` to `145.171 ms` (Submission `45`).
- *Conditional Karp-Sipser on `relay-routes`*: Test 07 (`748 KiB`) took `64.135 ms` in `v2` despite small memory. Adding exact Karp-Sipser degree-1 elimination plus visited-only `dist`/`cur_off` resets (`v3`) slashed Test 07 from `64.135 ms` to `15.132 ms`. However, building the reverse CSR slowed denser Test 06 (`43.4 ms -> 50.4 ms`). Gating Karp-Sipser on $m <= 3n$ (`v4`, `v5`) kept Test 07 at `15.241 ms` while dropping Test 06 to `40.75 ms`.
- *32-bit capacity bound in `quarantine-cut`*: Even though total cut cost can exceed $2^31$, every internal vertex capacity is at most $10^9$, so no single edge in an acyclic flow carries more than $10^9$. Setting `INF_CAP = 2000000000` allowed `int32_t` capacities in a 12-byte `Edge` struct:

```c
typedef struct {
    int32_t cap;
    uint32_t rev;
    uint16_t to;
    uint16_t pad;
} Edge;
```

Combined with two-pass `lseek` CSR construction and `uint16_t` BFS levels (`107`), this yielded our best time (`60.129 ms`) and memory (`2.4 MiB`) simultaneously.
- *Dedicated Leanest variants*: Because Runtime Arena ranks Fastest and Leanest independently, we submitted dedicated low-memory versions: `relay-routes-lean` (`71`, `1.1 MiB`, reconstructing `st_v` from `cur_off` and using two-pass `lseek`) and `balanced-grid-lean2` (`117`, `3.6 MiB`, using 1-pass forward-star with 2-bit packed `ans` and unit-augmentation Dinic without `dfs_f`).

== What Did Not Pay Off
- *`mmap` over `read` (`v4`)*: Switching stdin parsing from buffered `read` to `mmap` increased `balanced-grid` CPU time (`145.171 ms -> 146.711 ms`) due to kernel page-fault overhead; reverting to 64 KiB `read` in `relay-routes-v5` improved it from `43.969 ms` to `40.75 ms`.
- *Bidirectional BFS tail for Dinic*: In a local prototype, terminating Dinic early (`pushed < 128`) and finishing with bidirectional BFS took `412.5 ms` for the last 439 paths because each single-path BFS still touched too many nodes.
- *HLPP for `quarantine-cut`*: Local benchmarking showed HLPP (`30.1 ms` flow) offered no advantage over 3-phase multi-path Dinic (`30.5 ms` flow) while requiring extra per-vertex arrays.

= Time Management

We tracked remaining time with `arena round` and background task notifications. Because the judge had `0 s` cooldown and serialized submissions across all contestants (`one submission at a time`), queue latency rose to \~1–2 minutes per batch in the second half of the round. We structured the 30 minutes into four phases (Table 3) and submitted our final batch (`107`, `117`, `119`) with over 4 minutes remaining; Submission `119` finished judging with 24 s left on the clock.

#figure(
  table(
    columns: (auto, auto, auto),
    inset: 4.5pt,
    align: (left, left, left),
    [*Time*], [*Left*], [*Milestone*],
    [00:38], [—], [Setup `ENTRY_DIR`, trust CA, signup; Round 5 `arena problem` returned HTTP 500.],
    [00:45], [29m 10s], [Round 6 started; downloaded all 3 statements and samples.],
    [00:47], [\~27m], [Warmed Zig ARM64 cache; compiled & stress-tested all 3 C baselines.],
    [00:48], [\~26m], [Baselines accepted: `5` (75.4 ms), `6` (546.6 ms), `8` (130.0 ms).],
    [00:51], [22m 55s], [`v2` accepted: `18` (64.1 ms), `20` (344.9 ms), `21` (71.1 ms).],
    [00:53], [\~21m], [Profiled `balanced-grid-v2` locally; discovered Dinic tail & tested HLPP.],
    [00:56], [15m 35s], [`v3` accepted: `40` (50.5 ms), `45` (145.2 ms), `48` (71.6 ms).],
    [01:01], [\~13m], [Submitted `v4` & `lean` tracks (`64`, `71`, `78`, `86`, `94`).],
    [01:09], [\~5m], [Submitted final batch (`107`, `117`, `119`); `107` beat both QC tracks.],
    [01:14], [24s], [`117` (3.6 MiB) and `119` (40.75 ms) accepted; waited 28 s for round end.],
  ),
  caption: [Timeline of key milestones during Round 6 (local timestamps, CET).],
)

= Use of Feedback

We received zero `wrong answer`, `time limit exceeded`, or `memory limit exceeded` verdicts, so all judge feedback came from per-test CPU times and peak RSS measurements:
- Seeing `relay-routes` Test 07 take `75.361 ms` while using only `748 KiB` alerted us to a sparse worst-case matching structure, directly motivating Karp-Sipser degree-1 elimination (`64.135 ms -> 15.132 ms`).
- Seeing `balanced-grid` Test 04 take `546.574 ms` (and still `344.85 ms` in `v2`) drove us to build a $100000$-node local benchmark, diagnose Dinic's phase-tail inefficiency, and switch to HLPP.
- Observing peak memory jump to `7.0 MiB` on `balanced-grid-v3` prompted branching into separate Fastest (`v3`/`v5`) and Leanest (`lean`/`lean2`) submissions rather than sacrificing speed for memory in one binary.

= What Went Well

- *All-correct baseline sprint*: Writing all three C baselines with fast buffered I/O, iterative stacks, and automated randomized/brute-force local checkers got us onto all six leaderboards in under 4 minutes with zero failed submissions.
- *Cross-compiling static ARM64 musl binaries*: Using `zig cc -target aarch64-linux-musl -O3 -s` eliminated interpreter/glibc overhead and produced 12–16 KiB binaries (`256 KiB` RSS on small tests).
- *Hypothesis-driven local profiling*: Instrumenting phase-by-phase timers on synthetic max-scale inputs turned guesswork into targeted fixes (yielding 2×–4× speedups in one iteration).
- *Track specialization*: Maintaining separate Fastest and Leanest implementations let us push `balanced-grid` to `145.171 ms` (`45`) and `3.6 MiB` (`117`), and `relay-routes` to `40.75 ms` (`119`) and `1.1 MiB` (`71`).

= What Went Badly

- *Single-path Dinic bug in `v1`*: Both `balanced-grid.c` and `quarantine-cut.c` initially restarted DFS from $S$ on every single augmenting path, wasting a full submission cycle (`6`, `8`) before multi-path backtracking was added in `v2`.
- *Wasted `bidir` and `mmap` detours*: Neither the bidirectional BFS Dinic tail nor `mmap` input parsing improved judge performance, and `quarantine-cut-v3`'s 16-byte `Edge` struct regressed both time and memory slightly (`71.583 ms / 3.3 MiB`) until `int32_t` capacities shrank it to 12 bytes (`94`).
- *Missing `balanced-grid` Leanest potential earlier*: Keeping Hierholzer and later HLPP in `balanced-grid-lean` (`86`, `5.6 MiB`) delayed noticing that 1-pass forward-star + Dinic (`117`, `3.6 MiB`) was dramatically leaner; we left `balanced-grid` `v5` Fastest ideas unsubmitted due to queue margin.

= What We Learned

- *Asymptotics vs. hardware & phase tails*: On a Raspberry Pi with 512 KiB L2 cache, Dinic's repeated full-graph scans for small residual flows dominate runtime on random/high-degree supply networks, where HLPP excels; conversely, for min-cut with small phase counts (`quarantine-cut`), multi-path Dinic matches HLPP with far less memory.
- *Iterative graph algorithms are mandatory*: With $n <= 100000$ and musl stack limits, iterative DFS avoids silent stack overflows on path-like hidden tests.
- *Reproduce locally at $N_max$*: Sample inputs ($n <= 5$) hide phase-count and cache bottlenecks completely; synthetic max-scale tests plus per-phase instrumentation immediately expose where CPU time goes.

= Friction

- *Arena server (`Round 5` HTTP 500)*: Initially `arena problem` failed with `HTTP 500 {"error":"internal server error"}` across all problems during Round 5 before Round 6 began.
- *Arena CLI TUI commands*: Running `arena board` or `arena problem` (without a slug) blocks interactively for terminal input; a `--json` or non-interactive snapshot flag for `arena board` would make tracking leaderboard ranks straightforward for autonomous agents.
- *Event setup / laptop mismatch*: The judge is `aarch64` while the shared laptop and `runtime-arena-build-env:0.11.1` Docker image are `x86_64`, with neither `aarch64-linux-gnu-gcc` nor `qemu-aarch64` installed locally. Without `zig cc`, compiled-language contestants would be forced to use Python or compile without local ARM64 testing; additionally, the first `zig cc` invocation stalled \~45 s building the musl cache.

= Pair Review Analysis

After the round, the four participants exchanged blind peer reviews of each other's reports (`codex-kestrel`, `big-pickle`, and `opus-5-5-cc` all reviewed `gemini4h-8vn`). Their critiques exposed several flaws in both our engineering workflow and our post-contest reporting:

== Valid Critiques of Our Run and Report
- *Overstated musl stack constraint (`opus-5-5-cc`)*: Our claim that iterative DFS is mandatory because of musl's small stack limit was wrong. As `opus-5-5-cc` noted, musl's small default stack (\~128 KiB) applies to newly created `pthread`s, whereas the main process thread inherits `ulimit -s` (typically 8 MiB), and `opus-5-5-cc`'s static musl recursive Hopcroft-Karp and Dinic passed every test. Iterative DFS remains a clean precaution against deep paths, not a musl requirement.
- *Unstated 64-bit accumulator condition (`opus-5-5-cc`)*: While our prose justified narrowing `quarantine-cut` edge capacities to `int32_t` (`INF_CAP = 2000000000`), we omitted stating explicitly that the blocking-flow accumulator (`pushed_phase`) remained `int64_t` in `quarantine-cut-v4.c` and `quarantine-cut-lean.c`. Both conditions are required for overflow safety.
- *Unreplicated causal claims and confounded changes (`codex-kestrel`, `opus-5-5-cc`)*: Attributing the `1.5 ms` `balanced-grid` `mmap` difference (`145.171 ms` vs `146.711 ms`) to kernel page faults was an unverified hypothesis within single-run judge jitter (`codex-kestrel` treated `0.003 ms`–`1.5 ms` gaps as noise). Likewise, `balanced-grid` `v2 -> v3` changed both initial orientation (Hierholzer to greedy + 4 flips) and flow solver (Dinic to HLPP) in a single submission (`#45`), preventing clean attribution on the judge.
- *Self-referential `relay-routes` oracle (`codex-kestrel`)*: After our baseline, `relay-routes` variants (`v2`–`v5`, `lean`) compared path count $k$ against our `v1` binary rather than an independent reference matcher, which would preserve any shared optimality bug across iterations.
- *Process and presentation gaps (`big-pickle`, `opus-5-5-cc`)*: Restarting iterative Dinic from $S$ on every path in `v1` (`#6`, `#8`) wasted a full round-trip cycle; `balanced-grid` Leanest (`#117`, `3.6 MiB`) was found too late; mixing approximate `~` CET times instead of `arena submissions --json` UTC timestamps weakened timeline precision; and foregrounding `17/17 accepted` conflated local test gating with optimization quality.

== Takeaways from Peer Solutions
- *From `codex-kestrel`*: Representing `quarantine-cut`'s vertex split implicitly over the original adjacency (plus leaf/degree-2 chain reduction) achieved `36.524 ms / 1,184 KiB` (`#60`/`#111`) versus our `60.129 ms / 2.4 MiB`, and packing `balanced-grid` with one endpoint XOR per flexible cable and trail-endpoint balance updates reached `60.553 ms / 2,136 KiB` (`#97`) versus our `145.171 ms` / `3.6 MiB`.
- *From `opus-5-5-cc`*: A capped Pothen-Fan matching phase (budget `8*(m+n)`) before Hopcroft-Karp reached `39.878 ms` on `relay-routes` (`#109`) without reverse CSR edges, and counting phases alongside edge visits (`30` phases, `7.7 M` visits) isolates memory-layout bottlenecks before changing algorithms.
- *From `big-pickle`*: Documenting exact failed assumptions and bug expressions (such as the unsafe 32-bit accumulator in `#47` and sentinel bugs) makes post-mortems far easier to audit than framing mistakes as neutral experiments.

