# Hybrid Identity Lab

I connected my Windows Server 2022 Active Directory domain, `corp.local`, to Microsoft Entra ID in `hybrididentity.onmicrosoft.com`. I compared sign-in methods, investigated a duplicate email alias and recovered a cloud account after moving a user outside the synchronization scope.

**[Practical report (PDF)](evidence/Hybrid-Identity-Lab-Evidence.pdf)** / [Screenshot and CSV index](evidence/evidence-index.md) / [PowerShell scripts](#reusable-powershell-scripts)

The [scope test](evidence/evidence-index.md#scope-deletion-and-recovery) is the quickest way to see what happened. Pages 4 and 5 of the report compare the cloud user before and after recovery.

## Main findings

1. **The password-validation location depends on the authentication method.** PHS validates passwords in Entra using synchronized derived data. PTA validates against on-premises AD through an authentication agent. Seamless SSO can avoid another password prompt by supplying a Kerberos ticket.
2. **Moving a synchronized user outside the selected OU can delete its cloud account.** The `Scope_Test` experiment produced a pending deletion, a successful deletion export and an entry in Deleted users. Returning the same AD object to scope led to recovery. The recorded cloud Object ID matched before and after recovery.

## Topology and configuration

```mermaid
flowchart TD
    AD["AD DS: corp.local"] -->|"Directory import"| CONNECT["Entra Connect Sync"]
    CONNECT -->|"Directory export"| ENTRA["Microsoft Entra ID"]
    CLIENT["CLIENT-01: Alice"] -->|"Cloud application sign-in"| ENTRA
    CLIENT -->|"Windows sign-in and Kerberos"| AD
```

The diagram shows logical services. AD DS and Connect were used on the lab server; the diagram does not imply separate production servers.

| Component | Recorded configuration |
| --- | --- |
| Server role | Existing Windows Server AD lab and Entra Connect Sync server, referred to as SERVER-01 in the project |
| Client | Domain-joined CLIENT-01 |
| AD domain / NetBIOS name | `corp.local` / `CORP` |
| Microsoft Entra tenant | `hybrididentity.onmicrosoft.com` |
| Custom domain used in the original lab | `hybrididentity.site`, verified and added as an alternative AD UPN suffix |
| Installation path | **Custom installation with PHS**, rather than the Express installation proposed in the initial brief |
| Initial selected OUs | `HybridSyncPilot` and `TestUsers` in the installation evidence |
| Final recorded included OU | `OU=HybridSyncPilot,DC=corp,DC=local` |
| Excluded OU used in the experiment | `OU=ExcludedFromSync,DC=corp,DC=local` |
| Later authentication configuration | PTA and Seamless SSO; the configuration capture also showed PHS enabled |
| User source-anchor attribute | `mS-DS-ConsistencyGuid` |

**About the evidence.** I ran the original lab in `hybrididentity.onmicrosoft.com`. After losing access, I rebuilt the lab to capture missing screenshots. The [evidence index](evidence/evidence-index.md) identifies the recreated checks, including the zero-error report and the PowerShell validation runs.

## Documented results

| Activity | Observed result |
| --- | --- |
| Domain and UPN setup | Custom domain verification, alternative UPN suffix and test-user UPN changes were recorded. |
| IdFix remediation | Anuj, Charles and Shyamali had `TopLevelDomain` findings for `@corp.local` UPNs. Their updates to `@hybrididentity.site` were marked [COMPLETE](evidence/screenshots/idfix-corrections-complete.png). The [follow-up CSV](evidence/exports/IdFix_After_UPN.csv) contains headers only. |
| Initial synchronization | Alice and Bob appeared in Entra with on-premises synchronization indicated. |
| PTA | Agent/configuration evidence and a sign-in event with PTA authentication details were captured. |
| Seamless SSO | Applied policy, Alice's My Apps session and an `HTTP/autologon.microsoftazuread-sso.com` Kerberos ticket were captured. Still images do not establish whether a password prompt appeared during the session. |
| Duplicate address | Connect Health identified two users with the same alias. After I removed it from Tanmay, the AD query returned only Shyamali. The [zero-error report](docs/duplicate-attribute-test.md#cloud-result-and-evidence-limitation) comes from the recreated lab. |
| Scope deletion and recovery | Entra deletion export: `Deletes = 1`. Return export: `Adds = 1`, followed by a confirming import. The cloud Object ID matched. |
| Script validation (recreated lab) | ADSync was running. The pilot OU contained seven users. After my delta request, [all six connector operations](evidence/screenshots/delta-sync-completed.png) succeeded. |

I used [IdFix](https://github.com/microsoft/idfix) as a legacy tool. Its schema warning excluded some attributes, including `proxyAddresses`. I checked the duplicate address separately in AD and Connect Health.

## Documentation

- [Authentication methods and outage behavior](docs/auth-methods-compared.md)
- [Attribute flow and identity anchors](docs/attribute-flow.md)
- [Duplicate proxy-address experiment](docs/duplicate-attribute-test.md)
- [OU scope deletion and recovery](docs/scope-deletion-recovery.md)
- [Evidence by test, with screenshots and CSVs](evidence/evidence-index.md)
- [Written walkthrough](#walkthrough)

## Reusable PowerShell scripts

I tested these scripts in the recreated lab. The [recorded results](evidence/evidence-index.md#script-validation) cover the service, scheduler, OU inventory, delta request and completed connector runs.

| Script | Purpose |
| --- | --- |
| [Start-DeltaSync.ps1](scripts/Start-DeltaSync.ps1) | Imports ADSync, checks service/scheduler/activity, supports `-WhatIf`, and requests a delta cycle when its checks permit it. |
| [Get-SyncStatus.ps1](scripts/Get-SyncStatus.ps1) | Reports ADSync service status, scheduler settings and current connector activity. |
| [Get-ScopeObjects.ps1](scripts/Get-ScopeObjects.ps1) | Lists names, object types and distinguished names beneath the included OU, with optional CSV export. |

Use Windows PowerShell 5.1 on the Connect server for the ADSync scripts. The inventory script requires the ActiveDirectory module and directory read access.

From the repository root, report status and create an inventory:

```powershell
.\scripts\Get-SyncStatus.ps1

New-Item -ItemType Directory -Path .\evidence\exports -Force | Out-Null
$inventoryCsv = Join-Path .\evidence\exports ('ou-scope-inventory-{0}.csv' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

.\scripts\Get-ScopeObjects.ps1 -CsvPath $inventoryCsv |
    Format-Table Name, ObjectType, DistinguishedName -AutoSize -Wrap

Test-Path -LiteralPath $inventoryCsv
```

The parent directory is created before export because the recorded first attempt failed when its destination folder did not exist. The subsequent run saved the CSV successfully.

The output is an **OU-scope inventory**. OU membership alone does not prove that every object is eligible for synchronization or exported successfully.

Preview a delta request:

```powershell
.\scripts\Start-DeltaSync.ps1 -WhatIf
```

When the lab is ready to process pending changes, request the cycle:

```powershell
.\scripts\Start-DeltaSync.ps1
```

A delta cycle includes exports and can process pending deletions. `Success` from the request means it was accepted; the completed Operations entries establish the subsequent run results. This distinction follows the [scheduler model](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-feature-scheduler).

In the recreated lab, the [PowerShell result](evidence/screenshots/delta-sync-request.png) shows that the scheduler accepted the request. The [Operations history](evidence/screenshots/delta-sync-completed.png) shows what finished. The published excerpt omits the connector names.

| Connector in the recreated lab | Delta Import | Delta Synchronization | Export |
| --- | --- | --- | --- |
| `corp.local` | success | success | success |
| Microsoft Entra ID | success | success | success |

These runs validate the delta script. I could not verify the final Connect Health status of the original tenant.

## Evidence and scope of conclusions

The [evidence index](evidence/evidence-index.md) links selected screenshots and all nine CSV exports. The [directory issue snapshots](evidence/evidence-index.md#idfix-and-pre-sync-checks) include a blank UPN outside the pilot OU.

The recovered user's Object ID was `209f03c7-6d97-46a8-9ce9-61a72cdbd32f`. Its later Overview also showed **Disabled**. The evidence supports identity continuity, not a successful post-recovery sign-in.

Outage behavior and manual PHS fallback are documented explanations. No controlled outage or failover measurements are claimed.

## Walkthrough

1. **Check the sign-in method.** Compare the [initial PHS selection](evidence/screenshots/connect-installation-phs.png) with the [later PTA sign-in event](evidence/screenshots/pta-signin-details.png). The first shows a configuration choice. The second shows which method handled a password sign-in.
2. **Trace the duplicate address.** [Event 6941](evidence/screenshots/duplicate-event-error.png) and [Connect Health](evidence/screenshots/duplicate-health-error.png) identify the conflict. The [later directory query](evidence/screenshots/duplicate-ad-corrected.png) shows Shyamali as the only AD owner of the alias.
3. **Follow one account through recovery.** The [scope test](evidence/evidence-index.md#scope-deletion-and-recovery) shows what happened when I moved `Scope_Test` outside the pilot OU and returned it. Compare the [original Object ID](evidence/screenshots/scope-object-id-before.png) with the [later Object ID](evidence/screenshots/scope-object-id-after.png). The ID stayed the same even though the sign-in suffix changed.

## References

- [Microsoft: choose a hybrid authentication method](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/choose-ad-authn)
- [Microsoft: synchronization architecture](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/concept-azure-ad-connect-sync-architecture)
- [Microsoft: configure filtering](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-configure-filtering)
- [Microsoft: restore deleted users](https://learn.microsoft.com/en-us/entra/fundamentals/users-restore)
