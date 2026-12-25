# 04 Limitations and Next Steps

## Detection gaps

- **Rule 100500 does not check MFA.** Add `<field name="additionalEventData.MFAUsed">^No$</field>`, then test one event with MFA and one without.
- **Rule 100020 is broad.** Add user and host conditions and use a backup folder that ordinary users cannot write to.
- **Rules 100004, 100005 and 100020 are untested.**
- **Account Lockout auditing is off.** Enable it if lockout events are needed.

## Active response (configured, not validated)

- `win_route-null` is bound to rule 92026. It expects a source IP, which a process creation event is not expected to provide.
- `win_route-null` is defined twice, with different executables.
- `kill_malicious_process` is bound to rule 100003, which is not in `local_rules.xml`.

## Data and scope

- CloudTrail events are sample data read from a file, not a live AWS integration.
- Azure Activity Logs appear in the diagram as an alternative and were not implemented.
- The brute-force test used loopback on the domain controller, so it does not represent a remote attacker.
- There is one Windows host and no separate workstation in this documentation.
