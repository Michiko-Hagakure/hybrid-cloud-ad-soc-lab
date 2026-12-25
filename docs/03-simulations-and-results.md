# 03 Attack Simulations and Results

Run these only on systems you own or are authorized to test.

## Scenario 1: Password guessing (T1110.001)

Twelve failed SMB logons against `sweetplum\Administrator` over loopback.

```cmd
for /l %i in (1,1,12) do @net use \\127.0.0.1\IPC$ /user:sweetplum\Administrator WrongPass%i >nul 2>&1
```

A PowerShell version is available in `simulate-ad-bruteforce.ps1`.

![Brute-force simulation](images/BruteForce-Test-LogOns.png)

**Observed (Dec 26, 2026, about 02:30):**

- 60122 (logon failure) and 60104 (audit failure) in the dashboard
- 60204 (level 10, multiple logon failures) delivered to Discord

![Failed logons in Threat Hunting](images/day4-discover-failed-logons.png)

![Discord alert](images/day4-discord-alert-60204-60205.png)

**Triage points:** check the target account, source address and logon type, the number of failures and their time span, and whether a successful logon for the same account followed.

## Scenario 2: Discovery (T1033, T1082, T1087, T1069)

```powershell
whoami; hostname; net user; net localgroup Administrators
```

![Discovery commands](images/discover-discovery-pshellcommand-test.png)

**Observed (Dec 26, 2026, about 02:36):** rules 92031 and 92033, both level 3. These are below the Discord threshold of 10, so they appear only in the dashboard.

![Discovery alerts](images/day4-discover-discovery-92031.png)

**Triage points:** check the parent process, the user, and what else ran on the host around the same time. Administrators run these commands too, so one alert alone is weak evidence.

## Scenario 3: Cloud console login

See [rule 100500](02-detection-rules.md#rule-100500-aws-console-login). This was validated with `wazuh-logtest`; no dashboard or Discord alert is documented for it.
