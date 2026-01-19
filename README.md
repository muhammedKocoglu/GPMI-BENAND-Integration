# GPMI-BENAND ECC Integration Resources

This repo collects artifacts used in an academic study on integrating the
i.MX6 GPMI NAND ECC driver with Toshiba BENAND (NAND with built-in ECC).
It includes test scripts, example logs, and a kernel patch used for a
Linux 5.4.47-based setup.

## Repo layout

- `Tests/` scripts for stress and speed testing on target hardware.
- `Log/` example logs from stress and speed tests.
- `Patch/` kernel patch used for the integration work.

## Kernel baseline

The example environment in the logs uses Linux `5.4.47` on i.MX6.

## Tests

### Stress test (UBIFS + UBI)

`Tests/stress_part.sh` does a continuous copy/verify loop on a UBIFS volume
and reports ECC-related indicators (max erase count and bad PEB count).

Key behaviors:
- Attaches UBI device 7 and mounts `/dev/ubi7_0` to `/mnt/testfs`.
- Creates a 4 MB random source file.
- Copies to UBIFS, verifies MD5, drops caches, and repeats.

### Speed test (dd read/write)

`Tests/speedtest.sh` performs a set of `dd` write/read measurements with
different block sizes. Example output is captured in
`Log/speed-test_results.log`, including "before" and "after" read speeds.

## Logs

- `Log/UBIFS-Error-example.log` shows an example UBIFS CRC error and the
  filesystem switching to read-only mode during stress testing.
- `Log/speed-test_results.log` shows the measured read/write throughput
  for the speed test script.

## Patch

`Patch/0001-gpmi-benand-ecc-integration.patch` is the integration patch
applied to the kernel tree (example baseline: 5.4.47).
