#!/usr/bin/env bash
# Watchdog: keeps one dynisland daemon alive, restarting it after a crash/kill.
# Also adopts a daemon started elsewhere (just watches it). Stop for good: pkill -f dynisland/launch.sh; dynisland kill
export GDK_DEBUG=no-portals   # skips the ~85s xdg-desktop-portal wait
RUN="${XDG_RUNTIME_DIR:-/tmp}"
sleep() { command sleep "$@" 9>&- & wait $!; }   # no lock fd in children; interruptible so SIGTERM acts at once
alive() { pgrep -f '(^|/)\.?dynisland(-wrapped)? daemon$' >/dev/null; }

exec 9>"$RUN/dynisland-launch.lock"   # one launcher at a time
flock -n 9 || { echo "launcher already running" >&2; exit 1; }

child=
trap '[ -n "$child" ] && kill "$child" 2>/dev/null; exit 0' TERM INT HUP

# Keep the workspace pill (script-activity-0-left) extended: re-send after each daemon (re)start and every 10 min.
# Args to activity-notification: <activity> <mode 1=compact> <duration>.
last_pid=; last_pin=0
pin_workspaces() {
  local pid; pid=$(pgrep -f '(^|/)\.?dynisland(-wrapped)? daemon$' | head -1)
  if [ "$pid" != "$last_pid" ] || (( SECONDS - last_pin > 600 )); then
    sleep 3   # let the activities register after a (re)start
    dynisland activity-notification 'script-activity-0-left@ScriptModule' 1 3600000 >/dev/null 2>&1 9>&-
    last_pid=$pid; last_pin=$SECONDS
  fi
}

delay=1
while true; do
  if alive; then
    pin_workspaces
    sleep 5; continue
  fi
  # crash leftovers: stale socket ("already running") and orphaned script children
  rm -f "$RUN/dynisland/dynisland.sock"
  pkill -f "$HOME/.config/dynisland/scripts/"
  # `dynisland daemon` forks into the background and the parent exits at once, so judge success by liveness
  dynisland daemon 9>&- & child=$!
  wait "$child"; child=
  sleep 3
  if alive; then delay=1; else
    delay=$(( delay < 30 ? delay * 2 : 30 ))   # failed to start: exponential backoff up to 30s
    echo "dynisland failed to start, retrying in ${delay}s" >&2
    sleep "$delay"
  fi
done
