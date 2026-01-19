#!/bin/sh

log() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

TESTFILE="/home/root/testfile.bin"

# Run dd write tests (from /dev/zero -> file)
run_write_tests() {
  # Each item: "bs count [conv]"
  WRITE_TESTS='
10 1048576 conv=fsync
100 1048576 conv=fsync
1K 102400 conv=fsync
100K 1024 conv=fsync
1M 100 conv=fsync
1M 100 conv=fsync
1M 100 conv=fsync
'

  log "----- WRITE -----"
  echo "$WRITE_TESTS" | while read -r bs count conv; do
    [ -n "$bs" ] || continue
    log "[write] dd if=/dev/zero of=$TESTFILE bs=$bs count=$count $conv"
    dd if=/dev/zero of="$TESTFILE" bs="$bs" count="$count" $conv || die "write failed (bs=$bs count=$count)"
  done
}

# Run dd read tests (from file -> /dev/null)
run_read_tests() {
  # Each item: "bs"
  READ_TESTS='10 100 1K 100K 1M 1M 1M'

  log "----- READ -----"
  echo "$READ_TESTS" | while read -r bs; do
    [ -n "$bs" ] || continue
    log "[read] dd if=$TESTFILE of=/dev/null bs=$bs"
    dd if="$TESTFILE" of=/dev/null bs="$bs" || die "read failed (bs=$bs)"
  done
}

# Speed test (write + read)
speed_test() {
  log "========== SPEED TEST =========="
  log "Test file: $TESTFILE"
  log ""

  run_write_tests
  log ""
  run_read_tests

  log ""
  log "========== SPEED TEST DONE =========="
}
