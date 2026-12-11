#!/bin/sh
set -eu

cd "$(dirname "$0")"
. ./publisher.env
export XDG_CONFIG_HOME="$PWD"

next=$(date +%s)

while :; do
  number=$(od -An -N2 -tu2 /dev/urandom | awk '{print 1 + ($1 % 100)}')
  stamp=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
  payload=$(printf '{"measured_at":"%s","random_value":%s}' "$stamp" "$number")

  if timeout 15 mosquitto_pub -h "$BROKER_HOST" -p "$BROKER_PORT" \
    -q 1 -t classroom/random -m "$payload"; then
    printf 'Published %s\n' "$payload"
  else
    printf 'Publish failed at %s\n' "$stamp" >&2
  fi

  next=$((next + 120))
  now=$(date +%s)
  if [ "$next" -le "$now" ]; then
    next=$((next + ((now - next) / 120 + 1) * 120))
  fi
  sleep "$((next - now))"
done
