#!/bin/bash
set -u

resync_seconds=${RESYNC_SECONDS:-86400}
settle_seconds=${SETTLE_SECONDS:-3}
enable_timeout_seconds=${ENABLE_TIMEOUT_SECONDS:-60}

enable_discards() {
  local device name
  for device in /dev/mapper/pvc-*; do
    [ -e "$device" ] || continue
    name=${device##*/}
    [[ $(cryptsetup status "$name" 2>/dev/null) =~ flags:[^$'\n']*discards ]] && continue
    timeout "$enable_timeout_seconds" cryptsetup --allow-discards --persistent --key-file /crypto/CRYPTO_KEY_VALUE refresh "$name" &&
      echo "enabled discards on $name" ||
      echo "failed to enable discards on $name" >&2
  done
}

wait_for_device_change() {
  if read -r -t "$resync_seconds" -u "${watcher[0]}" _; then
    while read -r -t "$settle_seconds" -u "${watcher[0]}" _; do :; done
  elif [ $? -le 128 ]; then
    echo "inotifywait exited" >&2
    exit 1
  fi
}

# Device nodes are created under a temporary name and renamed, so the real name only arrives as moved_to.
coproc watcher { inotifywait -m -q -e create,moved_to /dev/mapper; }
trap 'kill "$watcher_PID"; exit 0' TERM INT

enable_discards
while true; do
  wait_for_device_change
  enable_discards
done
