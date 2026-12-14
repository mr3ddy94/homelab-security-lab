# Network reconnaissance with Nmap

| | |
|---|---|
| **Tactic** | Discovery |
| **Technique** | T1046 Network Service Discovery |
| **Attacker** | Parrot OS (10.10.10.5) |

> ⚠️ Lab only. Run this exclusively against the isolated lab network described in [01-architecture](../docs/01-architecture.md).

## Objective
Find live hosts and exposed services on the lab subnet, then confirm the IDS and SIEM see the scan.

## Attack
```bash
# Host discovery
nmap -sn 10.10.10.0/24
# SYN scan of top ports + service/version detection
sudo nmap -sS -sV --top-ports 1000 10.10.10.20,30
# Aggressive scan of Metasploitable2 (OS, scripts, traceroute)
sudo nmap -A -p- 10.10.10.30 -oN evidence/01-recon-nmap/ms2-full.txt
```

## Expected detection
| Source | Rule | Expected |
|---|---|---|
| Suricata | 86601 → **100200** | `ET SCAN` signatures for the SYN/version scan |
| Suricata | **100201** | 10+ scan alerts from 10.10.10.5 within 2 minutes |
| ubuntu-web01 Apache | 31101 / 31151 | 400 errors from NSE HTTP scripts during `-A` |

## Hunt
Wazuh dashboard → *Threat Hunting*:
```
rule.id:(100200 or 100201) and data.src_ip:10.10.10.5
```

## Mitigation
- Default-deny ingress firewall on servers; expose only required ports.
- Treat repeated scan alerts from an internal host as a possible compromised machine and investigate it.

## My results  <!-- fill in after running the exercise -->

- **Date run:**
- **Detected?** ☐ Yes ☐ Partially ☐ No
- **Rule IDs that fired:**
- **Time from attack to alert:**
- **Screenshots:** `evidence/01-recon-nmap/` (attack terminal, Wazuh alert, alert JSON)
- **What I learned / what I'd tune:**
