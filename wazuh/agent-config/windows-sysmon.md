# Windows endpoints (win10-client01, win-dc01)

1. Install the Wazuh agent from the Wazuh dashboard (*Agents → Deploy new agent → Windows*); it generates the exact MSI command for your manager IP.
2. Install Sysmon with a community config:
   ```powershell
   Invoke-WebRequest https://download.sysinternals.com/files/Sysmon.zip -OutFile Sysmon.zip
   Expand-Archive Sysmon.zip
   Invoke-WebRequest https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml -OutFile sysmon.xml
   .\Sysmon\Sysmon64.exe -accepteula -i sysmon.xml
   ```
3. Add to `C:\Program Files (x86)\ossec-agent\ossec.conf` and restart the agent (`Restart-Service WazuhSvc`):
   ```xml
   <localfile>
     <location>Microsoft-Windows-Sysmon/Operational</location>
     <log_format>eventchannel</log_format>
   </localfile>
   ```
4. On **win-dc01** enable *Audit Security Group Management* (Group Policy → Advanced Audit Policy → Account Management) so events 4728/4732/4756 are generated for rule 100220.
