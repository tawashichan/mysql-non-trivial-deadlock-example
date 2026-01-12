#!/usr/bin/env bash
set -euo pipefail

compose="docker compose"
log_root="logs"

$compose down -v --remove-orphans
$compose up -d db

until $compose exec -T db mysqladmin ping -proot -h 127.0.0.1 --silent >/dev/null 2>&1; do
  sleep 1
done

ts="$(date +%Y%m%d%H%M%S)"
run_dir="$log_root/run_secondary_${ts}"
mkdir -p "$run_dir"
tx1_log="$run_dir/tx1.log"
tx2_log="$run_dir/tx2.log"

tx1_sql="$(mktemp)"
tx2_sql="$(mktemp)"
trap 'rm -f "$tx1_sql" "$tx2_sql"' EXIT

cat >"$tx1_sql" <<'SQL'
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT * FROM deadlock.secondary_gap WHERE group_id = 20 FOR UPDATE;
DO SLEEP(2);
INSERT INTO deadlock.secondary_gap (id, group_id, note) VALUES (2, 20, 'from tx1');
COMMIT;
SQL

cat >"$tx2_sql" <<'SQL'
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT * FROM deadlock.secondary_gap WHERE group_id = 30 FOR UPDATE;
DO SLEEP(2);
INSERT INTO deadlock.secondary_gap (id, group_id, note) VALUES (3, 30, 'from tx2');
COMMIT;
SQL

$compose exec -T db mysql -uroot -proot -h 127.0.0.1 -vvv <"$tx1_sql" \
  >"$tx1_log" 2>&1 &
p1=$!
$compose exec -T db mysql -uroot -proot -h 127.0.0.1 -vvv <"$tx2_sql" \
  >"$tx2_log" 2>&1 &
p2=$!

wait "$p1" || true
wait "$p2" || true

$compose exec -T db mysql -uroot -proot -h 127.0.0.1 -e "SHOW ENGINE INNODB STATUS\G" \
  | sed -n '/LATEST DETECTED DEADLOCK/,+50p'

echo "tx1 log: $tx1_log"
echo "tx2 log: $tx2_log"
echo "run dir: $run_dir"
