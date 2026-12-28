#!/usr/bin/env sh
set -eu
CFG="${1:-certs.toml}"
awk -F'"' '/^host[[:space:]]*=/{print $2}' "$CFG" | while IFS= read -r host; do
  exp=$(openssl s_client -servername "$host" -connect "$host:443" </dev/null 2>/dev/null \
    | openssl x509 -noout -enddate | cut -d= -f2)
  utc=$(TZ=UTC date -u -d "$exp" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || printf '%s' "$exp")
  printf '%s\t%s\n' "$host" "$utc"
done