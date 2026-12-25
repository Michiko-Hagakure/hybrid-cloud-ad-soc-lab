# Hybrid Cloud & Active Directory SOC Detection Lab

A home lab for practicing SOC detection work. It collects telemetry from a Windows Server 2022 domain controller and AWS CloudTrail-format logs into Wazuh, detects simulated attacks, and sends high-severity alerts to Discord.

![Lab topology](D:\hybrid-cloud-ad-soc-lab\architecture)

## Objectives

- Build an Active Directory environment with logon auditing
- Collect endpoint telemetry with Sysmon and the Wazuh agent
- Simulate password guessing and discovery activity, then review the alerts
- Write and test custom Wazuh rules, including one for AWS console logins
- Forward alerts of level 10 and higher to Discord

## Tech Stack

| Area | Tools |
|---|---|
| SIEM | Wazuh 4.9.2 (manager, indexer, dashboard) on Ubuntu 24.04 |
| Endpoint | Windows Server 2022, Active Directory, Group Policy, Sysmon |
| Cloud telemetry | AWS CloudTrail sample events (JSON) |
| Alerting | Discord webhook |
| Virtualization | Oracle VirtualBox |

## Detection Results

| Scenario | Rules | Result |
|---|---|---|
| Password guessing against a domain account | 60122, 60204 | Detected, Discord alert received |
| Discovery commands in PowerShell | 92031, 92033 | Detected in the Wazuh dashboard |
| AWS console login | 100500 (custom) | Matched in `wazuh-logtest`; MFA check not yet implemented |

## Documentation

1. [Architecture and Setup](docs/01-architecture-and-setup.md)
2. [Detection Rules](docs/02-detection-rules.md)
3. [Attack Simulations and Results](docs/03-simulations-and-results.md)
4. [Limitations and Next Steps](docs/04-limitations-and-next-steps.md)

## Skills Practiced

- SIEM deployment and agent configuration
- Windows audit policy and log analysis
- Custom detection rule writing and testing
- Alert review and MITRE ATT&CK mapping
- Documenting detection gaps

## Disclaimer

All simulations were run in an isolated lab that I own, for learning purposes. CloudTrail data is sample data and does not come from a production AWS account. Do not run the simulation scripts on systems you are not authorized to test.

## Author

**Michiko Hagakure**
[Portfolio](https://michiko-hagakure.vercel.app)