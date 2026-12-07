///|
/// Whitebox tests for the server-side omit warm-up fix.
///
/// The summary must report only bytes/packets transferred during the measured
/// (post-omit) window. TestStats captures a per-stream baseline at the end of
/// the -O warm-up; the helpers subtract it from the final cumulative total.

///|
test "stats_bytes_after_omit: final cumulative minus warm-up baseline" {
  let st = TestStats::new()
  st.bytes[1] = 1000000L
  st.omit_base_bytes[1] = 150000L
  // 1000000 - 150000 = 850000 bytes in the measured window.
  assert_eq(stats_bytes_after_omit(st, 1), 850000L)
  // A stream with no captured baseline (omit=0 or unseen) reports the full
  // total — the subtraction is a no-op.
  st.bytes[3] = 500000L
  assert_eq(stats_bytes_after_omit(st, 3), 500000L)
}

///|
test "stats_packets_after_omit: final cumulative minus warm-up baseline" {
  let st = TestStats::new()
  st.packets[1] = 100L
  st.omit_base_packets[1] = 15L
  assert_eq(stats_packets_after_omit(st, 1), 85L)
  // No baseline -> full total.
  st.packets[3] = 42L
  assert_eq(stats_packets_after_omit(st, 3), 42L)
}

///|
test "stats_*_after_omit: empty TestStats (no data) yields zero" {
  let st = TestStats::new()
  assert_eq(stats_bytes_after_omit(st, 1), 0L)
  assert_eq(stats_packets_after_omit(st, 1), 0L)
}
