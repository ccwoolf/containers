#!/bin/sh
set -u

key_file=${KEY_FILE:-/crypto/CRYPTO_KEY_VALUE}
status=0

for device in /dev/mapper/pvc-*; do
  [ -e "$device" ] || continue
  name=${device##*/}

  if cryptsetup status "$name" | grep -q 'flags:.*discards'; then
    echo "skip $name: discards already enabled"
    continue
  fi

  if timeout 60 cryptsetup --allow-discards --persistent --key-file "$key_file" refresh "$name"; then
    echo "enabled discards on $name"
  else
    echo "failed to enable discards on $name" >&2
    status=1
  fi
done

exit $status
