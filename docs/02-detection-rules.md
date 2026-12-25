# 02 Detection Rules

## Built-in Wazuh rules observed

| Rule | Level | Description |
|---|---|---|
| 60104 | 5 | Windows audit failure event |
| 60122 | 5 | Logon failure: unknown user or bad password |
| 60204 | 10 | Multiple Windows logon failures |
| 92031 | 3 | Discovery activity executed |
| 92033 | 3 | Discovery activity spawned via PowerShell |

## Custom rules (`local_rules.xml`)

| Rule | Level | Purpose | Test status |
|---|---|---|---|
| 100001 | 5 | SSH failure from `1.1.1.1` (Wazuh's shipped example) | Not tested |
| 100004 | 8 | Failed sudo password attempt (child of 5404) | Not tested |
| 100005 | 10 | 3 matches of 100004 within 120 seconds | Not tested |
| 100020 | 0 | Suppress 92026 for a known SAM backup path | Not tested |
| 100500 | 10 | AWS `ConsoleLogin` | Tested with `wazuh-logtest` |

### Rule 100500: AWS console login

```xml
<rule id="100500" level="10">
  <decoded_as>json</decoded_as>
  <field name="eventSource">signin.amazonaws.com</field>
  <field name="eventName">ConsoleLogin</field>
  <description>AWS CloudTrail: ConsoleLogin detected without MFA (user: $(userIdentity.userName))</description>
  <mitre>
    <id>T1078.004</id>
  </mitre>
</rule>
```

**Current behavior:** the description says "without MFA", but the rule does not check `additionalEventData.MFAUsed`. It matches every console login, including failed logins and logins that used MFA.

```bash
sudo head -n 1 /var/log/cloud-telemetry/aws-cloudtrail.json | sudo /var/ossec/bin/wazuh-logtest
```

The test event was a successful login by `salad-cloud-admin` with `MFAUsed: No`. Rule 100500 matched at level 10.

`wazuh-logtest` also warned that MITRE technique `T1078.004` was not found in its database.

![wazuh-logtest result for rule 100500](images/day3-wazuh-logtest.png)

### Rule 100020: false positive suppression

The rule silences 92026 when `reg.exe` runs with a command line containing `C:\Users\Public\sam.hive`. It has no user, host or time condition. `C:\Users\Public` is writable by ordinary users, so an attacker who saves the SAM hive to that path would also be silenced. Narrow this before relying on it.
