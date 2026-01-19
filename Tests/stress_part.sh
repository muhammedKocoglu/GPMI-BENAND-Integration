#!/bin/sh

log() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

MOUNT_POINT="/mnt/testfs"
TEST_SRC="/home/root/testfile.bin"
TEST_DST="$MOUNT_POINT/testfile.bin"
UBI_SYS="/sys/class/ubi/ubi7"

# 1) Mount the partition
mount_partition() {
  ubiattach -m 7 -d 7 || die "ubiattach failed"
  mkdir -p "$MOUNT_POINT" || die "mkdir -p $MOUNT_POINT failed"

  # If already mounted, don't fail the script
  if mount | grep -q " on $MOUNT_POINT "; then
    log "[mount_partition] Already mounted on $MOUNT_POINT"
    return 0
  fi

  log "[mount_partition] Mounting UBIFS /dev/ubi7_0 -> $MOUNT_POINT..."
  /bin/mount -t ubifs -o sync,rw,noatime,assert=report /dev/ubi7_0 "$MOUNT_POINT" || die "mount failed"

  log "[mount_partition] OK"
}

# 2) Stressing fs
stress_fs() {
  cnt=0

  log "[stress_fs] Creating random source file once: $TEST_SRC (~4MB)"
  dd if=/dev/urandom of="$TEST_SRC" bs=1024000 count=4 || die "dd (create source) failed"

  while :; do
    cnt=$((cnt + 1))
    log "========== Loop: $cnt =========="

    # Source checksum
    src_md5="$(md5sum "$TEST_SRC" 2>/dev/null | awk '{print $1}')" || die "md5sum (source) failed"
    [ -n "$src_md5" ] || die "could not read source md5"
    log "[stress_fs] md5 (source): $src_md5"

    log "[stress_fs] Copying to UBIFS: $TEST_DST"
    cp "$TEST_SRC" "$TEST_DST" || die "cp failed"
    sync

    # Dest checksum
    dst_md5="$(md5sum "$TEST_DST" 2>/dev/null | awk '{print $1}')" || die "md5sum (dest) failed"
    [ -n "$dst_md5" ] || die "could not read dest md5"
    log "[stress_fs] md5 (dest):   $dst_md5"

    if [ -r "$UBI_SYS/max_ec" ]; then
      log "[stress_fs] UBI max_ec: $(cat "$UBI_SYS/max_ec")"
    else
      log "[stress_fs] UBI max_ec: (unavailable at $UBI_SYS/max_ec)"
    fi

    log "[stress_fs] Dropping caches..."
    sysctl -w vm.drop_caches=3 >/dev/null 2>&1 || die "sysctl drop_caches failed"

    if [ -r "$UBI_SYS/bad_peb_count" ]; then
      log "[stress_fs] UBI bad_peb_count: $(cat "$UBI_SYS/bad_peb_count")"
    else
      log "[stress_fs] UBI bad_peb_count: (unavailable at $UBI_SYS/bad_peb_count)"
    fi

    # Compare
    [ "$src_md5" = "$dst_md5" ] || die "MD5 mismatch! source=$src_md5 dest=$dst_md5"

    sleep 1
  done
}

# Main
mount_partition
stress_fs
