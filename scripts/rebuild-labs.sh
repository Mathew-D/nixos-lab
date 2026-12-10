#!/usr/bin/env bash
# Rebuild every lab host over ssh from teacher.
# lab01 goes first so its nix-serve cache is warm for the rest.
#
# Prerequisites:
#   - commit & push from teacher first; each host re-clones ~/nixos-lab
#     (flakes can't see uncommitted files, and a fresh clone avoids
#     dirty-tree merge failures — local edits on hosts are discarded)
#   - run on a machine that can ssh to *.bhs.local without a password
set -uo pipefail

LOGDIR="${REBUILD_LOGDIR:-${XDG_RUNTIME_DIR:-/tmp}/lab-rebuild-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$LOGDIR"
export REBUILD_LOGDIR="$LOGDIR"

# Re-exec from a snapshot copy: rebuild_teacher runs `git pull` inside
# this repo, which can rewrite this file mid-run. Bash reads scripts
# lazily by byte offset, so a changed file corrupts execution (seen as
# a bogus syntax error near the end of a successful run).
SELF=$(readlink -f "$0")
export REBUILD_SCRIPT_DIR=$(dirname "$SELF")
if [[ -z ${REBUILD_SNAPSHOT:-} && $SELF == "$HOME/nixos-lab/"* ]]; then
  export REBUILD_SNAPSHOT=1
  SNAP=$(mktemp /tmp/rebuild-labs.XXXXXX.sh)
  cat -- "$SELF" > "$SNAP"
  exec bash "$SNAP" "$@"
fi

echo "logs: $LOGDIR"

HOSTS=(lab{01..32})
ALL=("${HOSTS[@]}" teacher)
total=${#ALL[@]}

rebuild() {
  local host="$1"
  if ssh -o BatchMode=yes -o ConnectTimeout=10 "$host.bhs.local" \
      "rm -rf ~/nixos-lab && git clone -q https://github.com/Mathew-D/nixos-lab ~/nixos-lab && cd ~/nixos-lab && sudo nixos-rebuild switch --accept-flake-config --flake '.#$host'" \
      >"$LOGDIR/$host.log" 2>&1; then
    touch "$LOGDIR/$host.done"
  else
    touch "$LOGDIR/$host.failed"
    echo "$host" >>"$LOGDIR/failed.txt"
  fi
}

# teacher is the machine this script runs on: pull (not re-clone, since
# this repo is the source) and rebuild locally in parallel with the labs.
rebuild_teacher() {
  {
    cd ~/nixos-lab && git pull --ff-only || true &&
    sudo nixos-rebuild switch --accept-flake-config --flake .#teacher
  } >"$LOGDIR/teacher.log" 2>&1 \
    && touch "$LOGDIR/teacher.done" \
    || { touch "$LOGDIR/teacher.failed"; echo "teacher" >>"$LOGDIR/failed.txt"; }
}

echo "== lab01 (cache server) =="
rebuild lab01
if [[ -f $LOGDIR/lab01.failed ]]; then
  echo "lab01 failed; see $LOGDIR/lab01.log" >&2
  exit 1
fi

# lab05 is the second cache: rebuild it next so it pulls new paths from
# lab01 (local, fast) and is warm before half the fleet prefers it.
# Its failure is non-fatal — those hosts just fall back to lab01.
echo "== lab05 (second cache server) =="
rebuild lab05
if [[ -f $LOGDIR/lab05.failed ]]; then
  echo "lab05 failed (non-fatal); see $LOGDIR/lab05.log" >&2
fi

# Approximate closure size, used to estimate fleet download progress.
TOTAL_PATHS=$(ssh -o BatchMode=yes -o ConnectTimeout=10 lab01.bhs.local \
  'nix-store -qR /run/current-system | wc -l' 2>/dev/null || echo 0)
echo "estimated closure: $TOTAL_PATHS paths per host"

echo "== lab02..lab32 (minus lab05) + teacher (parallel) =="
for h in "${HOSTS[@]:1}"; do
  [[ $h == lab05 ]] && continue
  rebuild "$h" &
done
rebuild_teacher &

# Progress meter: poll marker files every 30s.
# Percent is coarse (hosts finish near-simultaneously), so also show
# each running host's current nixos-rebuild stage from its log.
while :; do
  finished=$(find "$LOGDIR" -maxdepth 1 \( -name '*.done' -o -name '*.failed' \) | wc -l)
  (( finished >= total )) && break
  running=()
  for h in "${ALL[@]}"; do
    [[ -f $LOGDIR/$h.done || -f $LOGDIR/$h.failed ]] || running+=("$h")
  done
  # Group running hosts by current stage; name hosts only for
  # non-"copying" stages so the line stays short during bulk downloads.
  declare -A count=() names=()
  fetched=0
  for h in "${running[@]}"; do
    stage=$(grep -aEo 'building the system configuration|copying path|activating the configuration|reloading the following|stopping the following|starting the following|switching to' \
      "$LOGDIR/$h.log" 2>/dev/null | tail -1)
    case "$stage" in
      "building the system configuration") stage="building" ;;
      "copying path") stage="copying" ;;
      "activating the configuration") stage="activating" ;;
      "reloading the following"*) stage="reloading" ;;
      "stopping the following"*) stage="stopping" ;;
      "starting the following"*) stage="starting-units" ;;
      "switching to"*) stage="switching" ;;
      *) stage="starting" ;;
    esac
    count[$stage]=$(( ${count[$stage]:-0} + 1 ))
    names[$stage]="${names[$stage]:-} $h"
    n=$(grep -ac 'copying path' "$LOGDIR/$h.log" 2>/dev/null || true)
    fetched=$(( fetched + ${n:-0} ))
  done
  # Fleet fetch % uses a fixed denominator (all hosts × estimated
  # closure), so it reflects true fleet-wide progress and doesn't
  # jump around as hosts finish. Per-host counts are approximate —
  # TOTAL_PATHS comes from lab01's closure.
  fetch_pct=0
  if (( TOTAL_PATHS > 0 )); then
    est=$(( total * TOTAL_PATHS ))
    fetch_pct=$(( fetched * 100 / est ))
    (( fetch_pct > 100 )) && fetch_pct=100
  fi
  parts=()
  for stage in starting building copying activating reloading stopping starting-units switching; do
    c=${count[$stage]:-0}
    (( c == 0 )) && continue
    if [[ $stage == copying ]]; then
      parts+=("$c copying")
    else
      parts+=("$c $stage (${names[$stage]# })")
    fi
  done
  printf '%s  hosts %d/%d — fleet fetch ~%d%% — %s\n' \
    "$(date +%H:%M:%S)" "$finished" "$total" "$fetch_pct" "${parts[*]}"
  sleep 30
done
wait

# GC every host once rebuilds settle: drop generations older than
# current+previous, then collect unreachable paths. Runs even if some
# hosts failed — a partial rebuild still leaves garbage behind.
echo "== GC (keep current + previous generation) =="
"$REBUILD_SCRIPT_DIR/gc-labs.sh" || echo "gc-labs.sh reported failures (see its summary above)" >&2

echo "== summary =="
if [[ -s $LOGDIR/failed.txt ]]; then
  echo "FAILED:"
  cat "$LOGDIR/failed.txt"
  echo "logs: $LOGDIR"
  exit 1
fi
echo "all $total hosts rebuilt OK — logs: $LOGDIR"
