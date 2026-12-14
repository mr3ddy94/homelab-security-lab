#!/usr/bin/env bash
# Snapshot every lab VM before an exercise (VirtualBox). Usage: ./snapshot-all.sh [label]
set -euo pipefail
label="${1:-clean}-$(date +%Y%m%d-%H%M)"
for vm in wazuh parrot ubuntu-web01 ubuntu-db01 metasploitable2 win10-client01 win-dc01; do
  if VBoxManage showvminfo "$vm" >/dev/null 2>&1; then
    VBoxManage snapshot "$vm" take "$label" --live && echo "snapshot $vm -> $label"
  fi
done
