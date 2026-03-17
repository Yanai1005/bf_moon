// Blackbox tests run against the package's public API. Use `@bf_moon` to import.
// Prefer high-level behaviors over implementation details.
// Run `moon test` to execute and `moon test --update` to refresh snapshots.

///|
test "empty string" {
  assert_eq(@bf_moon.compile(""), "")
}

///|
test "ascii A" {
  let result = @bf_moon.compile("A")
  // 'A' is ASCII 65; naive cost is 65, optimized should be shorter
  assert_true(result.length() < 65)
}

///|
test "japanese あ" {
  let result = @bf_moon.compile("あ")
  assert_true(result.length() > 0 && result.length() < 100)
}

///|
test "compile_last_char: りんご の末尾 ご" {
  let result = @bf_moon.compile_last_char("りんご")
  // compile("ご") と同一であること
  assert_eq(result, @bf_moon.compile("ご"))
}

///|
test "compile_last_char: 空文字列" {
  assert_eq(@bf_moon.compile_last_char(""), "")
}

///|
test "compile_last_char: 1文字" {
  assert_eq(@bf_moon.compile_last_char("あ"), @bf_moon.compile("あ"))
}