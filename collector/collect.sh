#!/bin/sh
collect() {
  while IFS= read -r hex; do
    row=$(printf '%s' "$hex" | xxd -r -p | jq -ers '
      select(length == 1) | .[0] | select(type == "object")
      | .measured_at as $t | .random_value as $c
      | select($t | type == "string")
      | select((try ($t | fromdateiso8601 | todateiso8601) catch null) == $t)
      | select($c | type == "number" and . >= 1 and . <= 100 and . == floor)
      | "\($t) \($c)"
    ') || { echo 'Invalid measurement' >&2; continue; }

    stamp=$(printf '%s' "${row%% *}" | tr T ' ' | tr -d Z)
    temp=${row#* }
    for attempt in 1 2 3; do
      if printf "INSERT INTO random_measurements (measured_at,random_value) VALUES ('%s',%s) ON DUPLICATE KEY UPDATE measured_at=measured_at;\n" "$stamp" "$temp" |
        timeout 10 mariadb --skip-ssl-verify-server-cert --connect-timeout=5 -h mysql -u collector cpu_monitor
      then
        printf 'Stored %s UTC | %s\n' "$stamp" "$temp"
        break
      fi
      sleep 3
    done
  done
}
while :; do
  mosquitto_sub -h mosquitto -i cpu-lab-collector -c -q 1 -R -F '%x' \
    -u collector -P "$COLLECTOR_PASSWORD" -t classroom/random | collect
  sleep 2
done
