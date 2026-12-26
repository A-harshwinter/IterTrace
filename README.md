# IterTrace

Track a CFD continuity residual across iteration counter rollbacks. This small
MoonBit prototype keeps the original line numbers so a plot can be traced back
to the solver transcript. It accepts a string in memory and has no external
dependencies. The demo uses fictional data.

## Run locally

Install the [MoonBit toolchain](https://www.moonbitlang.com/download/).
Run the following commands from the directory containing `moon.mod`.

```sh
moon check --deny-warn
moon test
moon run cmd/demo
```

The demo prints a small table followed by any line-level notices.

```text
line,segment,iteration,continuity
2,1,98,0.002
3,1,99,0.001
6,2,80,0.003
7,2,80,0.0029
9,2,82,0.0024
line 7 repeated iteration, retained
line 8 invalid sample, skipped
```

## Use the library

The local module is called `local/itertrace`. Inside this project, add the
following import to a caller's `moon.pkg`, as in [the demo](cmd/demo/moon.pkg).

```moonbit
import {
  "local/itertrace" @trace,
}
```

Call `scan` with the text of a residual table. To try another transcript, replace
the synthetic input in [cmd/demo/main.mbt](cmd/demo/main.mbt) and rerun the demo.

```moonbit
let report = @trace.scan("iter continuity\n10 0.2\n11 0.1\n5 0.3")
for s in report.samples {
  println((s.segment, s.iteration, s.continuity, s.line))
}
```

The last observation is in segment 2 on source line 4. A chart should draw
segments separately. A lower counter can mean a restart, an out-of-order row,
or a new run. Only the counter change is established by these data.

## Interpretation and constraints

* A header begins with `iter` and must contain exactly one `continuity`
  column. Matching ignores case. Headers may reorder the columns. An unsupported
  `iter` header suspends reading until another valid header appears.
* Rows use spaces or tabs, LF or CRLF, a nonnegative decimal Int32 counter and a
  finite nonnegative continuity value. Only the selected column is checked.
  The parser skips text messages and ignores data before the first header.
* `samples` preserve input order. The first segment is 1. A strictly lower
  accepted iteration starts another segment. An equal counter is retained and
  listed in `repeated_lines`. Both segments and source lines are one-based.
* `rejected_lines` records numeric candidate rows with an invalid counter or
  a missing or invalid selected value. These rows leave the comparison state
  untouched. `unsupported_headers` records missing or ambiguous columns.
* Input must be a single table stream. Numeric-looking messages in a mixed log
  may be misread as data. Silent restarts with increasing counters are invisible.
  This prototype neither reads binary solver files nor assesses convergence.

## Project status

This is an initial feasibility check. The proposed next stage is streaming
input, multi-field extraction, explicit reasons for diagnostics, and a separate
machine-readable export. The namespace `local` is for offline testing. No
registry publication or association with a solver vendor is implied.

The parser, tests and synthetic examples were written with AI assistance.
The MoonBit starter supplied the standard license text and ignore patterns.
The CI configuration adapts the starter's toolchain setup step.
See [LICENSE](LICENSE) for Apache-2.0 terms.
