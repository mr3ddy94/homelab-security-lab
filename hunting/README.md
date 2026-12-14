# Threat hunting

Hypothesis-driven hunts run in the Wazuh dashboard (*Threat Hunting → Events*, DQL syntax). Each hunt records the **hypothesis**, the **query**, what **normal** looks like, and what would be **suspicious**. Results go in the table at the bottom.

## H1 · Brute force that eventually succeeded
**Hypothesis:** an attacker guessed a password, so a success follows a burst of failures from the same source.
```
rule.groups:authentication_failed or rule.groups:authentication_success
```
Visualise `data.srcip` × `rule.groups` over time. **Suspicious:** one IP with dozens of failures and then a success.

## H2 · Logins at unusual hours
**Hypothesis:** stolen credentials get used outside working hours.
```
rule.groups:authentication_success and not data.srcuser:(ansible or backup)
```
Add a filter on `timestamp` for 00:00–05:00. **Normal:** scheduled jobs. **Suspicious:** interactive logins (`sshd`, Windows logon type 10).

## H3 · New listening services
**Hypothesis:** an attacker opened a bind shell or a persistence service.
```
rule.id:533
```
(Wazuh rule 533: *listened ports status (netstat) changed*.) **Suspicious:** high ports, or ports owned by `nc`, `python`, `bash`.

## H4 · Web shells and changes in the web root
**Hypothesis:** web exploitation led to a dropped web shell.
```
rule.groups:syscheck and syscheck.path:/var/www/html*
```
**Suspicious:** new `.php` files, especially right after web-attack alerts from the same period.

## H5 · Rare processes on Windows endpoints
**Hypothesis:** malware or living-off-the-land tools show up as rare process / parent pairs.
```
rule.groups:sysmon_event1
```
Build a table of `data.win.eventdata.parentImage` → `data.win.eventdata.image` sorted by **lowest** count. **Suspicious:** `winword.exe → powershell.exe`, `w3wp.exe → cmd.exe`, encoded PowerShell (`-enc`).

## H6 · Internal hosts scanning other internal hosts
**Hypothesis:** a compromised host is doing internal recon.
```
rule.id:(100200 or 100201) and not data.src_ip:10.10.10.5
```
(Excluding the known attacker VM.) **Suspicious:** any result at all.

## Hunt log  <!-- fill in as hunts are run -->

| Date | Hunt | Findings | Follow-up (new rule / tuning / ticket) |
|---|---|---|---|
| | | | |
