///|
test "CLI version uses the generated module version without requiring input" {
  for flag in ["-V", "--version"] {
    assert_eq(cli([flag]), Version(MODULE_VERSION))
  }
}
