#!/usr/bin/env bash
set -euo pipefail

run_ok() {
  local name="$1"
  shift
  echo
  echo "[$name]"
  echo "CMD: $*"
  local output
  output="$("$@" 2>&1)"
  echo "$output" | tail -n 4
  echo "RESULT: PASS"
}

run_fail() {
  local name="$1"
  shift
  echo
  echo "[$name]"
  echo "CMD: $*"
  local output
  if output="$("$@" 2>&1)"; then
    echo "$output"
    echo "RESULT: FAIL (command unexpectedly succeeded)"
    exit 1
  fi
  echo "$output" | tail -n 4
  echo "RESULT: PASS (expected failure)"
}

echo "Building binary for smoke demo..."
make native >/dev/null

echo
echo "Running ft_turing smoke demo..."

run_ok "help output" ./ft_turing --help
run_ok "unary add accepts valid input" ./ft_turing res/unary_add.json "111+11"
run_ok "palindrome accepts valid palindrome" ./ft_turing res/palindrome.json "abba"
run_ok "palindrome rejects invalid palindrome" ./ft_turing res/palindrome.json "abab"
run_ok "0n1n accepts valid word" ./ft_turing res/language_0n1n.json "000111"
run_ok "0n1n rejects invalid word" ./ft_turing res/language_0n1n.json "00111"
run_ok "02n accepts even number of zeros" ./ft_turing res/language_0_2n.json "0000"
run_ok "02n rejects odd number of zeros" ./ft_turing res/language_0_2n.json "000"
run_ok "machine 5 encoded unary add" ./ft_turing res/meta_unary_add_runner.json "A1+.|SqfH|Tq1q1Rq+f.Rf1f1Rf..H|I111+11."
run_fail "blocked machine is detected" ./ft_turing res/meta_unary_add_runner.json "A1+.|SqfH|Tq1q1Rq+f.Rf1f1Rf..H|I"
run_fail "input containing blank is rejected" ./ft_turing res/unary_add.json "11.1"

echo
echo "All smoke checks passed."
