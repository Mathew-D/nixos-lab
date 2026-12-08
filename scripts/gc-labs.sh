#!/usr/bin/env bash
# GC every lab host + teacher: prune the system profile to the current +
# previous generation, then nix-collect-garbage. Runs the logic directly
# over ssh rather than via nix-gc-keep2.service, so it works even on hosts
# still running the older (buggy) unit.
#
# Prerequisites: run on teacher; passwordless ssh + passwordless sudo on
# the labs (same as rebuild-labs.sh). Teacher's sudo will prompt once.
set -uo pipefail

LOGDIR="${XDG_RUNTIME_DIR:-/tmp}/lab-gc-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$LOGDIR"
echo "logs: $LOGDIR"

HOSTS=(lab{01..32} teacher)
total=${#HOSTS[@]}

read -r -d '' GC_SCRIPT <<'EOS' || true
set -euo pipefail
NIXENV=/run/current-system/sw/bin/nix-env
GC=/run/current-system/sw/bin/nix-collect-garbage
PROFILE=/nix/var/nix/profiles/system
gens=()
while read -r g _; do
  [[ $g =~ ^[0-9]+$ ]] && gens+=("$g")
done < <($NIXENV --profile "$PROFILE" --list-generations)
extra=$((${#gens[@]} - 2))
if (( extra > 0 )); then
  $NIXENV --profile "$PROFILE" --delete-generations ${gens[@]:0:extra}
fi
exec $GC
EOS

gc_host() {
  local host="$1"
  if [[ $host == teacher ]]; then
    printf '%s\n' "$GC_SCRIPT" | sudo bash -s >"$LOGDIR/$host.log" 2>&1
  else
    printf '%s\n' "$GC_SCRIPT" | ssh -o BatchMode=yes -o ConnectTimeout=10 \
      "$host.bhs.local" 'sudo bash -s' >"$LOGDIR/$host.log" 2>&1
  fi
  if [[ $? -eq 0 ]]; then
    touch "$LOGDIR/$host.done"
  else
    touch "$LOGDIR/$host.failed"
    echo "$host" >>"$LOGDIR/failed.txt"
  fi
}

for h in "${HOSTS[@]}"; do
  gc_host "$h" &
done

# Progress: GC on a full store can take 10+ min per host.
while :; do
  finished=$(find "$LOGDIR" -maxdepth 1 -name '*.done' -o -name '*.failed' | wc -l)
  (( finished >= total )) && break
  printf '%s  gc %d/%d done\n' "$(date +%H:%M:%S)" "$finished" "$total"
  sleep 30
done
wait

echo "== summary =="
if [[ -s $LOGDIR/failed.txt ]]; then
  echo "FAILED:"
  cat "$LOGDIR/failed.txt"
  echo "logs: $LOGDIR"
  exit 1
fi
echo "all $total hosts GC'd — logs: $LOGDIR"
