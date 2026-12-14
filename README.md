# Homelab Security Lab

[![Lint](https://github.com/mr3ddy94/homelab-security-lab/actions/workflows/lint.yml/badge.svg)](https://github.com/mr3ddy94/homelab-security-lab/actions/workflows/lint.yml)
![Wazuh](https://img.shields.io/badge/SIEM-Wazuh-3595F5)
![Suricata](https://img.shields.io/badge/IDS-Suricata-EF3B2D)
![Parrot OS](https://img.shields.io/badge/attacker-Parrot%20OS-05EEFF)

An isolated virtual lab where I **attack, detect and hunt**. Parrot OS is the attacker, a set of deliberately vulnerable Linux and Windows targets are the victims, and everything is monitored by a **Wazuh SIEM** plus a **Suricata network IDS**. The lab is used for penetration-testing practice, network security exercises, **detection engineering** (custom Wazuh rules) and **threat hunting**.

```mermaid
flowchart LR
    P["🦜 Parrot OS<br/>attacker"] -- attacks --> T["🎯 Targets<br/>Ubuntu web/DB · Metasploitable2<br/>Windows 10 · Windows Server DC"]
    T -- "agents / syslog" --> W["🛡️ Wazuh SIEM<br/>+ Suricata IDS"]
    P -. "network traffic" .-> W
    W --> D["📊 Alerts · hunts ·<br/>dashboards"]
```

## What's in this repo

| Path | Contents |
|---|---|
| [`docs/01-architecture.md`](docs/01-architecture.md) | Network design, IP plan, isolation approach, VM sizing |
| [`docs/02-build-guide.md`](docs/02-build-guide.md) | Step-by-step rebuild: Wazuh, Suricata, agents, Sysmon, DVWA |
| [`wazuh/rules/local_rules.xml`](wazuh/rules/local_rules.xml) | **Custom detection rules** (below) |
| [`wazuh/lists/`](wazuh/lists/) · [`auditd/`](auditd/) · [`wazuh/agent-config/`](wazuh/agent-config/) | CDB list, auditd rules, agent and manager config snippets |
| [`exercises/`](exercises/) | Six attack → detect → hunt → mitigate exercises mapped to MITRE ATT&CK |
| [`hunting/`](hunting/) | Hypothesis-driven threat hunts with Wazuh queries and a hunt log |
| [`logtest/`](logtest/) | Sample events for testing rules with `wazuh-logtest` before live attacks |
| [`scripts/`](scripts/) | Lab verification (reachability, isolation check) and snapshot helpers |
| [`evidence/`](evidence/) | Screenshots and outputs from my own runs |

## Custom detections

| Rule | Level | Detects | Data source | ATT&CK |
|---|---|---|---|---|
| `100200` | 8 | Nmap/port scan (Suricata `ET SCAN` signatures) | Suricata `eve.json` | T1046 |
| `100201` | 10 | Sustained scanning: 10+ scan alerts from one IP in 2 min | Correlation on 100200 | T1046 |
| `100210` | 12 | Reverse-shell tooling (`nc`, `ncat`, `socat`…) executed | auditd execve + CDB list | T1059.004 |
| `100220` | 13 | Member added to Domain Admins / Enterprise Admins / Administrators | Windows Security 4728/4732/4756 | T1098 |

These custom rules sit alongside Wazuh's default ruleset (SSH brute force 5712, web attacks 311xx, FIM 550/554, Sysmon). The alerts the lab produces feed my **[SOC Dashboard](https://github.com/mr3ddy94/soc-dashboard)** project.

## Exercises

| # | Exercise | Technique | Status |
|---|---|---|---|
| 01 | [Network recon with Nmap](exercises/01-recon-nmap.md) | T1046 | ☐ |
| 02 | [SSH brute force with Hydra](exercises/02-ssh-bruteforce.md) | T1110.001 | ☐ |
| 03 | [SQL injection against DVWA](exercises/03-web-sqli.md) | T1190 | ☐ |
| 04 | [vsftpd 2.3.4 backdoor (Metasploit)](exercises/04-vsftpd-backdoor.md) | T1190 / T1059.004 | ☐ |
| 05 | [Reverse-shell detection on Linux](exercises/05-reverse-shell-detection.md) | T1059.004 | ☐ |
| 06 | [AD persistence: Domain Admins change](exercises/06-ad-privilege-persistence.md) | T1098 | ☐ |

*Status is ticked when the exercise has been run and the evidence is committed in [`evidence/`](evidence/).*

## Skills demonstrated

- **SIEM engineering:** Wazuh deployment, agent onboarding, log source integration (auditd, Apache, Sysmon, syslog, Suricata JSON)
- **Detection engineering:** custom rules, frequency/correlation rules, CDB lists, testing with `wazuh-logtest`, ATT&CK mapping
- **Network security:** segmentation and isolation, IDS deployment and tuning
- **Offensive basics:** Nmap, Hydra, sqlmap, Metasploit against intentionally vulnerable targets
- **Threat hunting:** hypothesis → query → baseline → finding → new detection

## Safety

This lab uses deliberately vulnerable systems and real attack tools. Everything runs on an **internal-only virtual network** with no route to the internet or my home network (verified by [`scripts/verify-lab.sh`](scripts/verify-lab.sh)). Never point these techniques at systems you don't own or have written permission to test.

## Roadmap

- [ ] Wazuh active response: auto-block brute-force sources, then test bypasses
- [ ] Correlation rule: SSH success from an IP that brute-forced in the last 5 minutes
- [ ] Atomic Red Team tests on the Windows endpoint to measure ATT&CK coverage
- [ ] Ship alerts to the SOC Dashboard automatically from the Wazuh indexer API
- [ ] Add a pfSense firewall VM between "user" and "server" segments

## Related projects

- [SOC Dashboard](https://github.com/mr3ddy94/soc-dashboard): metrics and reporting for the alerts this lab generates
- [Phishing Analysis Pipeline](https://github.com/mr3ddy94/phishing-analysis-pipeline): email triage tooling
- [Shadow Access Hunter](https://github.com/mr3ddy94/shadow-access-hunter): Entra ID identity-risk review
