# Hybrid Identity Lab

I connected an existing Windows Server 2022 Active Directory domain to Microsoft Entra ID. I changed where users authenticate, diagnosed a duplicate email alias and recovered a cloud user after an OU move triggered deletion.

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
| September tenant domain | `hybrididentity.onmicrosoft.com` |
| Custom domain used in the original lab | `hybrididentity.site`, verified and added as an alternative AD UPN suffix |
| Installation path | **Custom installation with PHS**, rather than the Express installation proposed in the initial brief |
| Initial selected OUs | `HybridSyncPilot` and `TestUsers` in the installation evidence |
| Final recorded included OU | `OU=HybridSyncPilot,DC=corp,DC=local` |
| Excluded OU used in the experiment | `OU=ExcludedFromSync,DC=corp,DC=local` |
| Later authentication configuration | PTA and Seamless SSO; the configuration capture also showed PHS enabled |
| User source-anchor attribute | `mS-DS-ConsistencyGuid` |

The original configuration and scope test took place in September 2026. The December checks were separate sessions. The [evidence index](evidence/evidence-index.md) identifies which results came from each session.

## Documented results

| Activity | Observed result |
| --- | --- |
| Domain and UPN setup | Custom domain verification, alternative UPN suffix and test-user UPN changes were recorded. |
| IdFix remediation | Anuj, Charles and Shyamali had `TopLevelDomain` findings for `@corp.local` UPNs. Their updates to `@hybrididentity.site` were marked [COMPLETE](evidence/screenshots/idfix-corrections-complete.png). The [follow-up CSV](evidence/exports/IdFix_After_UPN.csv) contains headers only. |
| Initial synchronization | Alice and Bob appeared in Entra with on-premises synchronization indicated. |
| PTA | Agent/configuration evidence and a sign-in event with PTA authentication details were captured. |
| Seamless SSO | Applied policy, Alice's My Apps session and an `HTTP/autologon.microsoftazuread-sso.com` Kerberos ticket were captured. Still images do not establish whether a password prompt appeared during the session. |
| Duplicate address | The collision was recorded in ADSync and Health. The later AD query returned Shyamali as the sole owner of the tested alias. Clearance on the original cloud service remains unverified. |
| Scope deletion and recovery | Entra deletion export: `Deletes = 1`. Return export: `Adds = 1`, followed by a confirming import. The cloud Object ID matched. |
| Script validation | Status reporting, seven-object OU inventory/CSV, delta preview, accepted delta request and successful completed Operations were recorded on 21 December 2026. |

IdFix is retained as a legacy tool used in this lab. Microsoft [deprecated it on 30 June 2026](https://github.com/microsoft/idfix). Its schema warning excluded some attributes, including `proxyAddresses`, so the empty result is not a claim that every directory attribute was checked. The duplicate address was checked separately.

## Documentation

- [Authentication methods and outage behavior](docs/auth-methods-compared.md)
- [Attribute flow and identity anchors](docs/attribute-flow.md)
- [Duplicate proxy-address experiment](docs/duplicate-attribute-test.md)
- [OU scope deletion and recovery](docs/scope-deletion-recovery.md)
- [Evidence by test, with screenshots and CSVs](evidence/evidence-index.md)
- [Written walkthrough](#walkthrough)

## Reusable PowerShell scripts

The [recorded script results](evidence/evidence-index.md#script-validation) show the service status, OU inventory and accepted delta request.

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

The recorded request was accepted at `2026-12-21T21:31:40Z`. The following AD and Entra imports, synchronizations and exports all showed `success`. The selected final export had zero object changes, which is consistent with no pending changes for that export.

The [request screenshot](evidence/screenshots/delta-sync-request.png) shows acceptance. The subsequent Operations results are reported from the lab log. The public collection excludes a copy with edited connector names.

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

