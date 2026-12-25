# 01 Architecture and Setup

## Topology

![Lab topology](images/Lab-Topology.png)

| Host | Role | Details |
|---|---|---|
| `sweetflowerserver` | Ubuntu 24.04, Wazuh 4.9.2 manager, indexer, dashboard | Receives agent data and reads CloudTrail JSON |
| `sweetplumdc-01` | Windows Server 2022 domain controller (VirtualBox) | Sysmon and Wazuh agent. Appears in Wazuh as `windows-server-sakura` |
| Discord | Alerting | Webhook for alerts of level 10 and higher |

Domain controller network: internal adapter `10.10.10.50/24` (DNS `127.0.0.1`) and NAT adapter `10.0.2.15/24` (gateway `10.0.2.2`). Agents use ports 1514 (events) and 1515 (enrollment).

Note: alerts are sent to Discord by the manager's integration module, not by the dashboard. The diagram draws this link from the indexer/dashboard box.

## Active Directory baseline

| Item | Value |
|---|---|
| Domain | `sweetplum.local` (NetBIOS `SWEETPLUM`) |
| Domain mode | Windows2016Domain |
| OUs | Domain Controllers, Admins, Workstations, CorpUsers |
| Enabled users | `Administrator`, `salad` (test user) |
| Disabled users | `Guest`, `krbtgt` |
| Domain Admins | `Administrator` only |

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
Get-ADUser -Filter * -Properties Enabled, LastLogonDate | Select-Object SamAccountName, Enabled
Get-ADGroupMember "Domain Admins" | Select-Object Name, SamAccountName
```

![AD domain, OUs, users and groups](images/day1-ad-domain-users-groups.png)

## Audit policy

| Subcategory | Setting |
|---|---|
| Logon, Logoff, Special Logon | Success and Failure |
| Credential Validation | Success and Failure |
| Kerberos Authentication Service | Success and Failure |
| Account Lockout | No Auditing |
| Kerberos Service Ticket Operations | No Auditing |

```powershell
Get-GPO -All | Select-Object DisplayName, GpoStatus, ModificationTime; auditpol /get /category:"Logon/Logoff","Account Logon"
gpresult /r /scope computer | Select-String "Applied Group Policy Objects" -Context 0,10
```

![GPOs and audit policy](images/day1-gpo-audit-policy.png)

## Sysmon and Wazuh agent

Both services are running with automatic startup.

```powershell
Get-Service Sysmon*, WazuhSvc | Select-Object Name, DisplayName, Status, StartType
Get-WinEvent -LogName "Microsoft-Windows-Sysmon/Operational" -MaxEvents 1 | Select-Object TimeCreated, Id, LevelDisplayName
```

![Sysmon and Wazuh services](images/day2-sysmon-service-running.png)

## Manager configuration

CloudTrail-format logs are read from a local file (`ossec.conf`):

```xml
<localfile>
  <log_format>json</log_format>
  <location>/var/log/cloud-telemetry/aws-cloudtrail.json</location>
  <label key="integration">aws-cloudtrail</label>
  <label key="cloud.provider">aws</label>
</localfile>
```

Each event in that file must be on a single line. A pretty-printed sample is for reading only.

Discord integration (keep the real webhook URL out of the repository):

```xml
<integration>
  <name>custom-discord</name>
  <hook_url>YOUR_DISCORD_WEBHOOK_URL</hook_url>
  <level>10</level>
  <alert_format>json</alert_format>
</integration>
```

The `custom-discord` integration script must be present in `/var/ossec/integrations/`.
