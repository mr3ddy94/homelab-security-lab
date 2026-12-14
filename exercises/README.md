# Exercises

Each exercise follows the same format: **attack → expected detection → hunt → mitigation → my results**.

| # | Exercise | ATT&CK | Key detection |
|---|---|---|---|
| 01 | [Network reconnaissance with Nmap](01-recon-nmap.md) | T1046 | 100200/100201 |
| 02 | [SSH brute force with Hydra](02-ssh-bruteforce.md) | T1110.001 | 5712 → 5715 |
| 03 | [SQL injection against DVWA](03-web-sqli.md) | T1190 | 31103 + Suricata |
| 04 | [Metasploit: vsftpd 2.3.4 backdoor on Metasploitable2](04-vsftpd-backdoor.md) | T1190, | Suricata only |
| 05 | [Detecting reverse-shell tooling on Linux](05-reverse-shell-detection.md) | T1059.004 | 100210 |
| 06 | [AD persistence: adding a user to Domain Admins](06-ad-privilege-persistence.md) | T1098 | 100220 |
