# 02 · Build guide

These steps rebuild the lab from scratch. Commands assume the IP plan in [01-architecture.md](01-architecture.md).

> **Versions change.** Check the current Wazuh release and installer URL on the [Wazuh quickstart](https://documentation.wazuh.com/current/quickstart.html) before installing, and note the version you used in [`../evidence/README.md`](../evidence/README.md).

## 1. Wazuh server (Ubuntu Server 22.04, 10.10.10.10)

```bash
# Static IP via netplan, then:
sudo apt update && sudo apt -y upgrade          # while the temporary NAT NIC is attached
curl -sO https://packages.wazuh.com/<version>/wazuh-install.sh   # e.g. 4.x - see quickstart
sudo bash ./wazuh-install.sh -a                 # all-in-one: indexer + manager + dashboard
# Save the admin password the installer prints. Dashboard: https://10.10.10.10
```

Load the custom detections from this repo:

```bash
sudo cp wazuh/rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo cp wazuh/lists/suspicious-programs /var/ossec/etc/lists/
sudo chown wazuh:wazuh /var/ossec/etc/rules/local_rules.xml /var/ossec/etc/lists/suspicious-programs
# merge wazuh/agent-config/manager-ossec-snippets.xml into /var/ossec/etc/ossec.conf
sudo /var/ossec/bin/wazuh-logtest                # paste samples from logtest/ to verify
sudo systemctl restart wazuh-manager
```

## 2. Suricata IDS on the Wazuh server

```bash
sudo add-apt-repository ppa:oisf/suricata-stable -y
sudo apt install -y suricata
sudo suricata-update                              # pulls ET Open rules
```

Then apply the settings in [`../suricata/suricata-notes.md`](../suricata/suricata-notes.md) (`HOME_NET`, capture interface), and run `sudo systemctl enable --now suricata`.

## 3. Linux agents (ubuntu-web01, ubuntu-db01)

1. Wazuh dashboard → **Agents → Deploy new agent → Linux (DEB amd64)**, server address `10.10.10.10`, then run the generated command on the host.
2. `sudo apt install -y auditd && sudo cp auditd/wazuh-exec.rules /etc/audit/rules.d/ && sudo augenrules --load`
3. Merge [`../wazuh/agent-config/linux-agent-localfiles.xml`](../wazuh/agent-config/linux-agent-localfiles.xml) into `/var/ossec/etc/ossec.conf`, then run `sudo systemctl restart wazuh-agent`.
4. **ubuntu-web01 only:** install DVWA (Apache + PHP + MariaDB) per the [DVWA README](https://github.com/digininja/DVWA), and set the security level to *low* for the exercises.

## 4. Metasploitable2 (syslog forwarding)

The agent cannot run on Ubuntu 8.04, so forward syslog instead:

```bash
# on metasploitable2 (msfadmin/msfadmin - lab only)
echo '*.* @10.10.10.10:514' | sudo tee -a /etc/syslog.conf
sudo /etc/init.d/sysklogd restart
```

## 5. Windows hosts

Follow [`../wazuh/agent-config/windows-sysmon.md`](../wazuh/agent-config/windows-sysmon.md). Promote `win-dc01` to a domain controller for `lab.local` and join `win10-client01` to the domain.

## 6. Parrot OS (attacker, 10.10.10.5)

The tools are mostly preinstalled. Check: `nmap --version; hydra -h | head -1; sqlmap --version; msfconsole -v`.

## 7. Verify

```bash
bash scripts/verify-lab.sh          # from Parrot: reachability + expected open ports
```

In the Wazuh dashboard, every agent should show **Active**, and *Threat Hunting* should show events from each host within a few minutes.
