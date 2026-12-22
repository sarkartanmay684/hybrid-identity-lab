# Hybrid Identity Lab

An Active Directory and Microsoft Entra ID lab covering directory synchronization, password hash synchronization (PHS), pass-through authentication (PTA), Seamless SSO, duplicate-attribute troubleshooting, and recovery after an OU scope change.

The project extends an existing `corp.local` lab. The results below come from the recorded September 2026 experiments and December 2026 follow-up checks. These are separate capture sessions, not one uninterrupted deployment.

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

The original tenant domain identifies the September recovery test. A December Health capture has an edited tenant label, so that image is not used to establish continuity with the original tenant. The [duplicate-attribute report](docs/duplicate-attribute-test.md) explains this evidence limitation.

## Documented results

| Activity | Observed result |
| --- | --- |
| Domain and UPN setup | Custom domain verification, alternative UPN suffix and test-user UPN changes were recorded. |
| IdFix remediation | Anuj, Charles and Shyamali had `TopLevelDomain` findings for `@corp.local` UPNs. Their updates to `@hybrididentity.site` were marked `COMPLETE`, followed by an empty result and an after-export dialog. |
| Initial synchronization | Alice and Bob appeared in Entra with on-premises synchronization indicated. |
| PTA | Agent/configuration evidence and a sign-in event with PTA authentication details were captured. |
| Seamless SSO | Applied policy, Alice's My Apps session and an `HTTP/autologon.microsoftazuread-sso.com` Kerberos ticket were captured. The walkthrough recording has not been attached to this documentation. |
| Duplicate address | The collision was recorded in ADSync and Health. The later AD query returned Shyamali as the sole owner of the tested alias. Same-tenant cloud clearance needs the original Health evidence. |
| Scope deletion and recovery | Entra deletion export: `Deletes = 1`. Return export: `Adds = 1`, followed by a confirming import. The cloud Object ID matched. |
| Script validation | Status reporting, seven-object OU inventory/CSV, delta preview, accepted delta request and successful completed Operations were recorded on 21 December 2026. |

IdFix is retained as a legacy tool used in this lab. Microsoft [deprecated it on 30 June 2026](https://github.com/microsoft/idfix). Its schema warning excluded some attributes, including `proxyAddresses`, so the empty result is not a claim that every directory attribute was checked. The duplicate address was checked separately.

## Documentation

- [Authentication methods and outage behavior](docs/auth-methods-compared.md)
- [Attribute flow and identity anchors](docs/attribute-flow.md)
- [Duplicate proxy-address experiment](docs/duplicate-attribute-test.md)
- [OU scope deletion and recovery](docs/scope-deletion-recovery.md)
- [Evidence filenames, captions and capture context](evidence/evidence-index.md)
- [Walkthrough outline](docs/video-outline.md)

## Reusable PowerShell scripts

Keep the three tested `.ps1` files in `scripts/`. They are separate from this Markdown documentation package.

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

The screenshots establish the normal execution path and preview behavior. They do not claim separate execution of every paused-scheduler, staging-mode or already-running guard branch.

## Evidence and scope of conclusions

The evidence index maps suggested repository filenames to the numbered source log, `Hybrid Identity_Final and check for edits(2).docx`. Upload the selected original screenshots and CSVs using that index; they are not embedded in the Markdown package.

The recovered user's Object ID was `209f03c7-6d97-46a8-9ce9-61a72cdbd32f`. Its later Overview also showed **Disabled**. The evidence supports identity continuity, not a successful post-recovery sign-in.

Outage behavior and manual PHS fallback are documented explanations. No controlled outage or failover measurements are claimed.

## Walkthrough

Recording link: **not yet attached**.

<!-- Replace the status above with the actual recording URL after uploading the video. -->

Use the [video outline](docs/video-outline.md) to explain password validation, demonstrate the password-free SSO journey, and walk through the existing deletion/recovery evidence. The deletion experiment does not need to be repeated for the recording.

## Publication notes

Use original evidence or clearly labelled redacted copies. Remove passwords, MFA enrollment QR codes and other credentials from public files. Do not change tenant names, timestamps, identifiers or result values to make different runs appear continuous. Specific caption and ordering corrections are listed in the [evidence index](evidence/evidence-index.md#caption-and-order-corrections).

## References

- [Microsoft: choose a hybrid authentication method](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/choose-ad-authn)
- [Microsoft: synchronization architecture](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/concept-azure-ad-connect-sync-architecture)
- [Microsoft: configure filtering](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-configure-filtering)
- [Microsoft: restore deleted users](https://learn.microsoft.com/en-us/entra/fundamentals/users-restore)

