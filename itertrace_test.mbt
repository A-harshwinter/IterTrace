///|
test "a lower counter opens a segment and a tie stays observable" {
  let tr = @itertrace.scan("iter continuity\n98 .1\n99 .2\n80 .3\n80 .4\n82 .5")
  assert_eq(tr.samples.map(s => s.segment), [1, 1, 2, 2, 2])
  assert_eq(tr.samples.map(s => s.iteration), [98, 99, 80, 80, 82])
  assert_eq(tr.repeated_lines, [5])
}

///|
test "page headers may reorder columns without opening a segment" {
  let tr = @itertrace.scan(
    "output\r\nIter\tcontinuity x\r\n5\t2E-2 3\r\niter x Continuity time/iter\r\n6 5 1e-2 0:09 5",
  )
  assert_eq(tr.samples.map(s => s.continuity), [0.02, 0.01])
  assert_eq(tr.samples.map(s => s.line), [3, 5])
  assert_eq(tr.samples.map(s => s.segment), [1, 1])
}

///|
test "bad input never moves the last accepted iteration" {
  let tr = @itertrace.scan(
    "iter continuity\n20 0.1\n3 NaN\n21 -0.1\n22\n23 1e999\n-1 2\n19 0",
  )
  assert_eq(tr.rejected_lines, [3, 4, 5, 6, 7])
  assert_eq(tr.samples.map(s => s.segment), [1, 2])
}

///|
test "absence or ambiguity disarms the previous header" {
  let tr = @itertrace.scan(
    "1 10\niter continuity\n2 .2\niter x\n3 .9\niter continuity continuity\n4 .1 .3\niter continuity\n5 .4",
  )
  assert_eq(tr.unsupported_headers, [4, 6])
  assert_eq(tr.samples.map(s => s.iteration), [2, 5])
}

///|
test "no table yields no fabricated rows" {
  assert_eq(@itertrace.scan("\n \nStarting run\n7 42.0\n").samples.length(), 0)
}

///|
test "console separator and nested run messages are not bad samples" {
  let tr = @itertrace.scan(
    "iter continuity\n---- -----------\nRe-reading setup\n1 1e-8\n",
  )
  assert_eq(tr.rejected_lines.length(), 0)
  assert_eq(tr.samples.map(s => s.line), [4])
}
