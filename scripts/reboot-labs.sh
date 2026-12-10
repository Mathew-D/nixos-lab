#!/usr/bin/env bash
# Reboot every lab host + teacher over ssh from teacher.
#
# Sends `systemctl reboot` to all hosts in parallel, then polls until
# each one answers ssh again. teacher reboots itself last (detached,
# few seconds delayed) so this script can finish reporting first.
#
# Prereqs: ssh to *.bhs.local without a password; passwordless sudo.
set -uo pipefail

LOGDIR="${XDG_RUNTIME_DIR:-/tmp}/lab-reboot-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$LOGDIR"
echo "logs: $LOGDIR"

HOSTS=(lab{01..32})
# teacher is not polled: it reboots itself at the end of this script,
# and ssh'ing to teacher.bhs.local fails anyway (127.0.0.2, no host key).
total=${#HOSTS[@]}

reboot() {
  local host="$1"
  # systemctl reboot returns before the connection drops; BatchMode
  # ssh may exit non-zero on the reset — treat "reboot issued" as ok.
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$host.bhs.local" \
    'sudo systemctl reboot' >"$LOGDIR/$host.log" 2>&1 \
    && touch "$LOGDIR/$host.sent" \
    || { touch "$LOGDIR/$host.failed"; echo "$host" >>"$LOGDIR/failed.txt"; }
}

echo "== sending reboot to lab01..lab32 =="
for h in "${HOSTS[@]}"; do
  reboot "$h" &
done
wait

echo "== waiting for hosts to come back =="
deadline=$(( $(date +%s) + 600 ))  # 10 min cap
while :; do
  up=0
  for h in "${HOSTS[@]}"; do
    [[ -f $LOGDIR/$h.up ]] && { up=$((up+1)); continue; }
    if ssh -o BatchMode=yes -o ConnectTimeout=5 "$h.bhs.local" true 2>/dev/null; then
      touch "$LOGDIR/$h.up"
      up=$((up+1))
    fi
  done
  printf '%s  hosts up %d/%d\n' "$(date +%H:%M:%S)" "$up" "$total"
  (( up >= total || $(date +%s) >= deadline )) && break
  sleep 15
done

echo "== summary =="
missing=()
for h in "${HOSTS[@]}"; do
  [[ -f $LOGDIR/$h.up ]] || missing+=("$h")
done
if [[ -s $LOGDIR/failed.txt ]]; then
  echo "REBOOT NOT SENT TO:"
  cat "$LOGDIR/failed.txt"
fi
if (( ${#missing[@]} > 0 )); then
  echo "STILL DOWN: ${missing[*]}"
else
  echo "all $total hosts back up"
fi
echo "logs: $LOGDIR"

# Reboot teacher last so this script can finish reporting first.
(sleep 5 && sudo systemctl reboot) >/dev/null 2>&1 &
disown
exit 0
