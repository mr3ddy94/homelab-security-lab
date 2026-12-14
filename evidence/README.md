# Evidence

Screenshots and outputs from **my own runs** of each exercise. Nothing in this folder is generated.

Suggested layout:

```
evidence/
  lab-build/            # VM list, network settings, Wazuh agents "Active" page, Wazuh version
  logtest/              # wazuh-logtest output proving each custom rule fires
  01-recon-nmap/        # nmap output, Suricata eve.json alert, Wazuh alert detail
  02-ssh-bruteforce/
  ...
```

Guidelines:
- **Redact** anything not lab-related (host machine username, home IPs).
- Name screenshots by what they prove, e.g. `100200-alert-detail.png`, not `Screenshot 2026-12-14 at 10.42.png`.
- Link the key screenshot in each exercise's *My results* section.

**Lab build record**

| Item | Value |
|---|---|
| Hypervisor + version | |
| Wazuh version | |
| Suricata version / ET ruleset date | |
| Build completed | |
