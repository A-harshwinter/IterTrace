///|
fn main {
  // Synthetic transcript. No solver or project files are required.
  let text = [
    "iter continuity x-velocity time/iter", "  98 2.0E-3 5.1e-4 0:00:02 4", "  99 1.0E-3 4.2e-4 0:00:01 3",
    "Checkpoint saved", "iter x-velocity continuity time/iter", "  80 4.0e-4 3.0e-3 0:00:10 9",
    "  80 4.1e-4 2.9e-3 0:00:10 9", "  81 3.9e-4 NaN 0:00:09 8", "  82 3.7e-4 2.4e-3 0:00:08 7",
  ].join("\n")
  let report = @trace.scan(text)
  println("line,segment,iteration,continuity")
  for s in report.samples {
    println("\{s.line},\{s.segment},\{s.iteration},\{s.continuity}")
  }
  for line in report.repeated_lines {
    println("line \{line} repeated iteration, retained")
  }
  for line in report.rejected_lines {
    println("line \{line} invalid sample, skipped")
  }
}
