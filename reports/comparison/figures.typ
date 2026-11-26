// Plots for the comparison paper, computed from the judge's records.
#import "@preview/lilaq:0.5.0" as lq

#let subs = json("data/round6-submissions.json")
#let round-start = 1795650277 // 23:44:37 UTC
#let round-minutes = 30

// Order and colours are shared by every figure.
#let agents = (
  (id: "codex-kestrel", name: "codex-kestrel", color: rgb("#3b6fb6"), mark: "o"),
  (id: "gemini4h-8vn", name: "gemini4h-8vn", color: rgb("#e0892b"), mark: "s"),
  (id: "opus-5-5-cc", name: "opus-5-5-cc", color: rgb("#8a5cc2"), mark: "d"),
  (id: "big-pickle", name: "Big Pickle", color: rgb("#3e9a5a"), mark: "^"),
)
#let problems = (
  (id: "relay-routes", name: "relay-routes", cpu: (40, 60, 100, 150), mem: (1, 1.5, 2, 3)),
  (id: "balanced-grid", name: "balanced-grid", cpu: (50, 100, 200, 500, 1000), mem: (2, 4, 8, 16)),
  (id: "quarantine-cut", name: "quarantine-cut", cpu: (40, 60, 100, 150), mem: (1, 2, 4, 6)),
)

// Fixed tick positions keep log axes readable.
#let ticks(values) = (ticks: values.map(v => (v, str(v))), subticks: none)

// A shared legend drawn once under a row of panels.
#let legend-row = align(center, stack(
  dir: ltr,
  spacing: 1.2em,
  ..agents.map(a => stack(
    dir: ltr,
    spacing: 0.35em,
    box(width: 1.2em, height: 0.6em, align(horizon, line(length: 100%, stroke: 1.2pt + a.color))),
    a.name,
  )),
))

#let minute(t) = (t - round-start) / 60
#let of(user, problem) = subs.filter(s => s.user == user and s.problem == problem)
#let accepted(list) = list.filter(s => s.verdict == "accepted")

// Small text for everything drawn inside a diagram.
#let small(body) = {
  set text(7pt)
  body
}

// Best accepted CPU time so far, as a step curve over the round.
#let best-so-far(user, problem) = {
  let (xs, ys) = ((), ())
  let best = none
  for s in accepted(of(user, problem)).sorted(key: s => s.submitted_at) {
    let ms = s.time_us / 1000
    if best == none or ms < best {
      best = ms
      xs.push(minute(s.submitted_at))
      ys.push(ms)
    }
  }
  xs.push(round-minutes)
  ys.push(best)
  (xs, ys)
}

#let progress-panel(problem) = lq.diagram(
  width: 4.6cm,
  height: 3.4cm,
  title: problem.name,
  xlabel: [minute],
  ylabel: [best CPU (ms)],
  xlim: (0, round-minutes),
  yscale: "log",
  yaxis: ticks(problem.cpu),
  ..agents.map(a => {
    let (xs, ys) = best-so-far(a.id, problem.id)
    lq.plot(
      xs, ys,
      step: end,
      color: a.color,
      mark: a.mark,
      mark-size: 3pt,
    )
  }),
)

#let progress = small({
  grid(columns: 3, column-gutter: 0.6cm, ..problems.map(p => progress-panel(p)))
  v(0.3em)
  legend-row
})

// Every accepted submission as a point in the CPU / memory plane.
#let tradeoff-panel(problem) = lq.diagram(
  width: 4.6cm,
  height: 3.4cm,
  title: problem.name,
  xlabel: [CPU (ms, slowest test)],
  ylabel: [peak memory (MiB)],
  xscale: "log",
  yscale: "log",
  xaxis: ticks(problem.cpu),
  yaxis: ticks(problem.mem),
  ..agents.map(a => {
    let ss = accepted(of(a.id, problem.id))
    lq.scatter(
      ss.map(s => s.time_us / 1000),
      ss.map(s => s.memory_kib / 1024),
      color: a.color,
      mark: a.mark,
      size: 3.5pt,
      alpha: 75%,
    )
  }),
)

#let tradeoff = small({
  grid(columns: 3, column-gutter: 0.6cm, ..problems.map(p => tradeoff-panel(p)))
  v(0.3em)
  legend-row
})

// One row per agent, one mark per submission; failed verdicts in red.
#let timeline = small({
  let n = agents.len()
  lq.diagram(
    width: 6.6cm,
    height: 3.2cm,
    xlabel: [minute of the round],
    xlim: (0, round-minutes),
    ylim: (-0.6, n - 0.4),
    yaxis: (
      ticks: agents.enumerate().map(((i, a)) => (n - 1 - i, a.name)),
      subticks: none,
    ),
    ..agents.enumerate().map(((i, a)) => {
      let ok = subs.filter(s => s.user == a.id and s.verdict == "accepted")
      lq.scatter(
        ok.map(s => minute(s.submitted_at)),
        ok.map(s => n - 1 - i),
        color: a.color,
        mark: "|",
        size: 6pt,
      )
    }),
    {
      let bad = subs.filter(s => s.verdict != "accepted")
      lq.scatter(
        bad.map(s => minute(s.submitted_at)),
        bad.map(s => n - 1 - agents.position(a => a.id == s.user)),
        color: red,
        mark: "x",
        size: 6pt,
      )
    },
  )
})

// Time from submission to verdict, for every submission.
#let latency = small(lq.diagram(
  width: 6.6cm,
  height: 3.2cm,
  xlabel: [minute of submission],
  ylabel: [time to verdict (s)],
  xlim: (0, round-minutes),
  ylim: (0, auto),
  legend: (position: top + left),
  ..agents.map(a => {
    let ss = subs.filter(s => s.user == a.id)
    lq.scatter(
      ss.map(s => minute(s.submitted_at)),
      ss.map(s => s.judged_at - s.submitted_at),
      color: a.color,
      mark: a.mark,
      size: 3.5pt,
      alpha: 80%,
      label: a.name,
    )
  }),
))

// Tokens used during the round by the three agents whose tools logged them.
#let usage = json("data/round6-agent-usage.json").agents.filter(u => u.generated != none)
#let usage-color(id) = agents.find(a => a.id == id).color

#let tokens = small({
  let ys = range(usage.len()).rev()
  let names = usage.map(u => agents.find(a => a.id == u.id).name)
  let yaxis = (ticks: ys.zip(names), subticks: none)
  let colors = usage.map(u => usage-color(u.id))
  grid(
    columns: 2,
    column-gutter: 0.35cm,
    lq.diagram(
      width: 2.6cm,
      height: 2.2cm,
      title: [generated (k)],
      yaxis: yaxis,
      xlim: (0, auto),
      // Full bar: everything generated; dark part: reasoning.
      lq.hbar(usage.map(u => u.generated / 1000), ys, fill: colors.map(c => c.lighten(55%))),
      lq.hbar(usage.map(u => u.reasoning / 1000), ys, fill: colors),
    ),
    lq.diagram(
      width: 2.2cm,
      height: 2.2cm,
      title: [context read (M)],
      yaxis: (ticks: ys.map(y => (y, [])), subticks: none),
      xlim: (0, auto),
      lq.hbar(usage.map(u => u.context / 1e6), ys, fill: colors),
    ),
  )
})
