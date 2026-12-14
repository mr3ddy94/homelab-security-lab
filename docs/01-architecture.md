# 01 · Architecture

## Design goals

1. **Isolation.** Vulnerable machines must never be reachable from my home network or the internet.
2. **Visibility.** Every target sends logs to the SIEM, and a network IDS sees traffic between the attacker and the targets.
3. **Repeatability.** Snapshots before every exercise, so attacks can be replayed and detections re-tested.

## Network

```mermaid
flowchart LR
    subgraph HOST["Host machine (hypervisor)"]
      subgraph LAB["Internal network 'seclab' 10.10.10.0/24 (no internet)"]
        PARROT["Parrot OS<br/>attacker<br/>10.10.10.5"]
        WAZUH["Wazuh server<br/>manager + indexer + dashboard<br/>+ Suricata IDS<br/>10.10.10.10"]
        WEB["ubuntu-web01<br/>Apache + DVWA<br/>10.10.10.20"]
        DB["ubuntu-db01<br/>MySQL<br/>10.10.10.21"]
        MS2["Metasploitable2<br/>10.10.10.30"]
        WIN["win10-client01<br/>Sysmon<br/>10.10.10.40"]
        DC["win-dc01<br/>AD DS (lab.local)<br/>10.10.10.50"]
      end
    end
    WEB -- "agent 1514/tcp" --> WAZUH
    DB -- "agent" --> WAZUH
    WIN -- "agent" --> WAZUH
    DC -- "agent" --> WAZUH
    MS2 -- "syslog 514/udp" --> WAZUH
    PARROT -. "attacks" .-> WEB & DB & MS2 & WIN & DC
    WAZUH -. "promiscuous NIC<br/>sees all lab traffic" .- LAB
```

| Host | OS | Role | Logging to SIEM |
|---|---|---|---|
| `parrot` | Parrot Security OS | Attacker (Nmap, Hydra, sqlmap, Metasploit) | n/a |
| `wazuh` | Ubuntu Server 22.04 | Wazuh all-in-one + Suricata | Local (Suricata `eve.json`) |
| `ubuntu-web01` | Ubuntu Server 22.04 | Apache + DVWA (deliberately vulnerable web app) | Wazuh agent: auth, Apache, auditd, FIM |
| `ubuntu-db01` | Ubuntu Server 22.04 | MySQL, SSH | Wazuh agent: auth, auditd |
| `metasploitable2` | Ubuntu 8.04 (Metasploitable2) | Legacy vulnerable services | rsyslog forwarding (too old for the agent) |
| `win10-client01` | Windows 10 Enterprise eval | Domain workstation | Wazuh agent + Sysmon |
| `win-dc01` | Windows Server 2022 eval | Domain controller `lab.local` | Wazuh agent + Sysmon + security auditing |

## Hypervisor networking

- All lab VMs have **one NIC on an internal network** (VirtualBox: *Internal Network* `seclab`; VMware: a *Host-only/LAN segment* with DHCP disabled). Static IPs as above.
- The Wazuh server's lab NIC has **Promiscuous mode: Allow All**, so Suricata sees attacker↔target traffic.
- Machines that need updates get a **temporary second NIC on NAT**, which is removed after patching. **Metasploitable2 is never given NAT or bridged networking.**
- Snapshots are taken on every VM before each exercise (named `clean-YYYYMMDD`).

## Resources

| VM | vCPU | RAM | Disk |
|---|---|---|---|
| Wazuh server | 4 | 8 GB | 60 GB |
| Parrot OS | 2 | 4 GB | 40 GB |
| Ubuntu servers (×2) | 1 | 2 GB | 20 GB |
| Metasploitable2 | 1 | 512 MB | 8 GB |
| Windows 10 / Server 2022 | 2 | 4 GB | 50 GB |

Not every VM needs to run at once. A minimum useful set is **Wazuh + Parrot + ubuntu-web01 + Metasploitable2** (about 15 GB RAM).
