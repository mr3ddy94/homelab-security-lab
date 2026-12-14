# Suricata configuration (on the Wazuh server)

Edit `/etc/suricata/suricata.yaml`:

```yaml
vars:
  address-groups:
    HOME_NET: "[10.10.10.0/24]"
    EXTERNAL_NET: "any"            # in an isolated lab the attacker is *inside* HOME_NET

af-packet:
  - interface: enp0s8              # the lab NIC (check with `ip a`)
    cluster-id: 99
    cluster-type: cluster_flow

outputs:
  - eve-log:
      enabled: yes
      filetype: regular
      filename: eve.json
      types: [alert, http, dns, tls, ssh]
```

Because the attacker is on the same subnet, many ET rules written as `$EXTERNAL_NET -> $HOME_NET` will still fire with `EXTERNAL_NET: any`.

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml      # config test
sudo systemctl restart suricata
sudo tail -f /var/log/suricata/eve.json | grep '"event_type":"alert"'
```

Quick test from Parrot: `nmap -sS -p 1-1000 10.10.10.20`. You should see `ET SCAN` alerts in `eve.json`, then rule **100200** in Wazuh.
