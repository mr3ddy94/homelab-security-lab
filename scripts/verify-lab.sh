#!/usr/bin/env bash
# Run from the Parrot OS attacker VM. Checks reachability and expected services,
# and confirms the lab is isolated (no route to the internet).
set -u
declare -A HOSTS=(
  [wazuh]="10.10.10.10:443"
  [ubuntu-web01]="10.10.10.20:22,80"
  [ubuntu-db01]="10.10.10.21:22,3306"
  [metasploitable2]="10.10.10.30:21,22,80"
  [win10-client01]="10.10.10.40:445"
  [win-dc01]="10.10.10.50:53,88,389,445"
)
green() { printf '\e[32m%s\e[0m\n' "$*"; }; red() { printf '\e[31m%s\e[0m\n' "$*"; }

for name in "${!HOSTS[@]}"; do
  ip=${HOSTS[$name]%%:*}; ports=${HOSTS[$name]#*:}
  if ping -c1 -W1 "$ip" >/dev/null 2>&1 || nc -z -w2 "$ip" "${ports%%,*}" 2>/dev/null; then
    open=$(nmap -Pn -p "$ports" --open -oG - "$ip" 2>/dev/null | grep -oP '\d+/open' | cut -d/ -f1 | paste -sd, -)
    green "[UP]   $name ($ip) open: ${open:-none} (expected $ports)"
  else
    red   "[DOWN] $name ($ip)"
  fi
done

if curl -s -m 3 https://example.com >/dev/null 2>&1; then
  red "[WARN] Internet reachable from attacker VM - check lab isolation"
else
  green "[OK]   No internet route from the lab network"
fi
