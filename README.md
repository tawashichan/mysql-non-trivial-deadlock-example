# MySQL select-for-update miss deadlock repro

This repo provides a minimal environment to reproduce a non-obvious deadlock
caused by `SELECT ... FOR UPDATE` on a missing row (gap lock) under
REPEATABLE READ.

## Requirements

- Docker + Docker Compose v2

## How to run

```sh
chmod +x scripts/repro.sh
./scripts/repro.sh
```

Secondary index case:

```sh
chmod +x scripts/repro_secondary.sh
./scripts/repro_secondary.sh
```

If a deadlock is detected, the script prints the "LATEST DETECTED DEADLOCK"
section from `SHOW ENGINE INNODB STATUS`.

Note: the scripts connect via TCP (`-h 127.0.0.1`) to avoid auth_socket
behavior on `root@localhost` in some MySQL images.

## What the repro does

- Table `gap_test` is seeded with ids `1` and `4`, creating a gap.
- Tx1: `SELECT ... FOR UPDATE` on id `2` (missing) locks the gap.
- Tx2: `SELECT ... FOR UPDATE` on id `3` (missing) locks the same gap.
- Tx1 tries to insert `3`, Tx2 tries to insert `2`, creating a deadlock.

## Secondary index deadlock

- Table `secondary_gap` has a secondary index on `group_id`.
- Tx1: `SELECT ... FOR UPDATE` on `group_id = 20` (missing) locks the gap on the secondary index.
- Tx2: `SELECT ... FOR UPDATE` on `group_id = 30` (missing) locks the adjacent gap.
- Each transaction then inserts its own `group_id`, deadlocking on the secondary index gaps.
