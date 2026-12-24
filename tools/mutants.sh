#!/bin/bash
# Copyright 2026 The shed contributors
# SPDX-License-Identifier: Apache-2.0

# Shows that shed's tests find defects: breaks one thing in each of many copies of the can, and checks that the test
# named for it fails. The copies are packages of one build, which runs JOBS actions at a time (default 4).
#
#   tools/mutants.sh WORK [NAME...]
#
# WORK, which must not exist, gets the copies and the logs. NAMEs run only those mutants. The tests run with proofs off,
# since no contract speaks of a digest's value and a proof would accept most of these defects.

set -euo pipefail
root=$(dirname "$(dirname "$(realpath "$0")")")
[ $# -ge 1 ] || { echo "usage: $0 WORK [NAME...]" >&2; exit 2; }
[ ! -e "$1" ] || { echo "error: $1 exists" >&2; exit 1; }
mkdir -p "$1"
work=$(realpath "$1")
shift
only=" $* "
names=()
tests=()

# copy NAME: a package with the can's code, whose proofs are off.
copy() {
  mkdir "$work/$1"
  cp -r "$root/src" "$root/specs" "$root/proofs" "$work/$1/"
  sed -E 's/^(rattle_library|rattle_test)\($/&\n    proved = False,/' "$root/BUILD.bazel" > "$work/$1/BUILD.bazel"
}

# mutant NAME TEST FILE OLD NEW: OLD must be in FILE exactly once.
mutant() {
  local name=$1 test=$2 file=$3 old=$4 new=$5 source rest
  source=$(cat "$root/src/$file"; echo .)
  source=${source%.}
  rest=${source#*"$old"}
  [ "$rest" != "$source" ] || { echo "error: $name: $file has no such text" >&2; exit 1; }
  [ "${rest#*"$old"}" = "$rest" ] || { echo "error: $name: $file has that text more than once" >&2; exit 1; }
  grep -F "fn $test()" "$root/src/tests.rt" > /dev/null || { echo "error: $name: there is no test $test" >&2; exit 1; }
  [ "$only" = "  " ] || [[ $only == *" $name "* ]] || return 0
  names+=("$name")
  tests+=("$test")
  copy "$name"
  printf '%s' "${source/"$old"/"$new"}" > "$work/$name/src/$file"
}

cp "$root/MODULE.bazel" "$work/"
copy unbroken

mutant start-224 sha224_gives_the_standards_examples lib.rt 0xbefa4fa4 0xbefa4fa5
mutant start-256 sha256_gives_the_standards_examples lib.rt 0x5be0cd19, 0x5be0cd18,
mutant start-384 sha384_gives_the_standards_examples lib.rt 0x47b5481dbefa4fa4 0x47b5481dbefa4fa5
mutant start-512 sha512_gives_the_standards_examples lib.rt 0x5be0cd19137e2179 0x5be0cd19137e2178
mutant start-512-224 sha512_224_gives_the_standards_examples lib.rt 0x1112e6ad91d692a1 0x1112e6ad91d692a0
mutant start-512-256 sha512_256_gives_the_standards_examples lib.rt 0x0eb72ddc81c52ca2 0x0eb72ddc81c52ca3
mutant round-constant-32 sha256_gives_the_standards_examples words32.rt 0xc67178f2 0xc67178f3
mutant round-constant-64 sha512_gives_the_standards_examples words64.rt 0x6c44198c4a475817 0x6c44198c4a475816
mutant schedule-32 sha256_gives_the_standards_examples words32.rt '(early >> 3)' '(early >> 4)'
mutant schedule-64 sha512_gives_the_standards_examples words64.rt '(early >> 7)' '(early >> 8)'
mutant padding-bit hashes_no_bytes words32.rt '= 0x80;' '= 0x01;'
mutant padding-fits-32 pads_at_the_edges_of_a_block_of_64 words32.rt 'self.count >= 56' 'self.count >= 57'
mutant padding-fits-64 pads_at_the_edges_of_a_block_of_128 words64.rt 'self.count >= 112' 'self.count >= 113'
mutant second-block-32 pads_at_the_edges_of_a_block_of_64 words32.rt $'            last = [0u8; 64];\n' ''
mutant second-block-64 pads_at_the_edges_of_a_block_of_128 words64.rt $'            last = [0u8; 128];\n' ''
mutant length-32 sha256_gives_the_standards_examples words32.rt 'self.length << 3' 'self.length << 2'
mutant length-64 sha512_gives_the_standards_examples words64.rt 'self.length << 3' 'self.length << 2'
mutant whole-blocks-32 pieces_give_what_the_whole_gives words32.rt 'self.count == 0 && rest.len()' 'rest.len()'
mutant whole-blocks-64 pieces_give_what_the_whole_gives words64.rt 'self.count == 0 && rest.len()' 'rest.len()'
mutant full-block-32 pieces_give_what_the_whole_gives words32.rt $'compress(&mut self.state, &self.held);\n' $'\n'
mutant full-block-64 pieces_give_what_the_whole_gives words64.rt $'compress(&mut self.state, &self.held);\n' $'\n'
mutant length-of-pieces a_byte_at_a_time_gives_what_the_whole_gives words32.rt \
  'self.length.wrapping_add(data.len() as u64)' 'data.len() as u64'
mutant algorithm an_algorithm_is_its_function lib.rt 'sha512_256(data).to_vec()' 'sha256(data).to_vec()'
mutant output-length an_algorithm_is_its_function lib.rt 'Algorithm::Sha384 => 48' 'Algorithm::Sha384 => 64'


[ ${#names[@]} -gt 0 ] || { echo "error: no mutant has such a name" >&2; exit 1; }
status=0
(cd "$work" && "$root/tools/bazel.sh" test --keep_going --jobs="${JOBS:-4}" --test_output=errors //...) > "$work/build.log" 2>&1 || status=$?
(cd "$work" && "$root/tools/bazel.sh" shutdown)
log_of() { echo "$work/bazel-testlogs/$1/shed_test/test.log"; }

# Without a defect every test has to pass, or a failure would say nothing. Bazel's status is 3 when only tests fail.
[ "$status" = 3 ] || { echo "error: the build ended with $status and not with failed tests: see $work/build.log" >&2; exit 1; }
grep -E '^//unbroken:shed_test .*PASSED' "$work/build.log" > /dev/null ||
  { echo "error: the tests do not pass on the code as it is: see $work/build.log" >&2; exit 1; }

missed=0
for i in "${!names[@]}"; do
  name=${names[i]}
  test=${tests[i]}
  if grep -E "$test.*(FAILED|failed)|(FAILED|failed).*$test" "$(log_of "$name")" > /dev/null; then
    echo "found   $name: the test $test fails"
  else
    echo "MISSED  $name: the test $test does not fail: see $(log_of "$name")"
    missed=1
  fi
done
[ $missed = 0 ] || exit 1
echo "every defect was found: ${#names[@]}"
