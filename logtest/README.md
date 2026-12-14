# wazuh-logtest samples

Sample events for checking the custom rules **before** running real attacks:

```bash
sudo /var/ossec/bin/wazuh-logtest
# paste one line from a sample file, then read the "Phase 3: Completed filtering (rules)" output
```

| File | Should trigger |
|---|---|
| `suricata-nmap.json` | 86601 → **100200** (level 8) |
| `auditd-netcat.log` | 80792 → **100210** (level 12), *if* the CDB list is loaded |
| `sshd-bruteforce.log` | 5710 repeated → **5712** (paste 8+ times) |

These are hand-built, illustrative events. Field values may need small adjustments for your Wazuh version. Record the actual output in `evidence/logtest/`, which proves each rule was tested.
