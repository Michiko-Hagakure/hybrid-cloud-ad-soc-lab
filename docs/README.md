# Hybrid Cloud & Active Directory SOC Detection Lab

A home lab that collects Windows Active Directory, Sysmon and AWS CloudTrail-format telemetry into Wazuh, detects simulated attacks, and sends high-severity alerts to Discord.

## Documentation

| Document | Contents |
|---|---|
| [01 Architecture and Setup](01-architecture-and-setup.md) | Topology, hosts, AD baseline, audit policy, agent and manager configuration |
| [02 Detection Rules](02-detection-rules.md) | Custom and built-in rules, and their test status |
| [03 Attack Simulations and Results](03-simulations-and-results.md) | Commands run, alerts observed, evidence |
| [04 Limitations and Next Steps](04-limitations-and-next-steps.md) | Known gaps and planned fixes |

## Results at a glance

| Scenario | Detection | Status |
|---|---|---|
| Failed logons against a domain account | 60122, then 60204 (level 10) | Observed, Discord alert received |
| Account and host discovery from PowerShell | 92031, 92033 (level 3) | Observed in dashboard |
| AWS console login (sample CloudTrail event) | Custom rule 100500 (level 10) | Validated with `wazuh-logtest` only; MFA condition missing |

All attacks were simulated in an isolated lab that I own. The CloudTrail data is sample data, not from a production AWS account.
