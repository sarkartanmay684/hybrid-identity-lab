# Evidence index

Start with the [six-page practical report (PDF)](Hybrid-Identity-Lab-Evidence.pdf). Pages 4 and 5 follow one account through a cloud deletion and recovery.

The screenshots below show the relevant parts of the original captures. The step numbers refer to my private lab log. The scope test and the later script validation used different cloud connector names.

## Authentication and configuration

| Lab step | Evidence | What it shows |
| --- | --- | --- |
| 49 | [Initial sign-in selection](screenshots/connect-installation-phs.png) | I selected Password Hash Synchronization during Custom setup. |
| 62 | [Domain verification](screenshots/domain-verified.png) | The wizard shows hybrididentity.site as verified and uses userPrincipalName for sign-in. |
| 65 | [Source anchor](screenshots/source-anchor.png) | The wizard chose mS-DS-ConsistencyGuid. |
| 72 | [Final OU selection](screenshots/ou-filtering.png) | HybridSyncPilot is checked. TestUsers is unchecked. |
| 100 | [Sign-in details](screenshots/pta-signin-details.png) | Entra recorded a password sign-in through pass-through authentication. |
| 136 and 137 | [Alice’s My Apps session](screenshots/sso-myapps.png) and [Kerberos ticket](screenshots/sso-kerberos-ticket.png) | Alice reached My Apps and her cache contained an HTTP/autologon ticket. The images do not show the entire browser interaction. |

See [authentication methods](../docs/auth-methods-compared.md) and [attribute flow](../docs/attribute-flow.md).

## IdFix and pre-sync checks

| Evidence | Result |
| --- | --- |
| [Before](screenshots/idfix-before.png) and [completed actions](screenshots/idfix-corrections-complete.png), steps 24 and 25 | I updated three UPNs from corp.local to hybrididentity.site. The three actions show COMPLETE. |
| [UPN findings](exports/IdFix_Before_UPN.csv) and [UPN follow-up](exports/IdFix_After_UPN.csv) | The first file identifies three users. The follow-up CSV contains headers only. |
| [Earlier IdFix export](exports/IdFix_Before.csv) and [follow-up](exports/IdFix_After.csv) | A separate export pair, distinct from the three UPN corrections. |
| Pre-sync issues [before](exports/PreSync-Before/Directory-Issues.csv) and [after](exports/PreSync-After/Directory-Issues.csv) | Both retain a blank UPN for an account outside the pilot OU. |
| Directory objects [before](exports/PreSync-Before/Directory-Objects.csv) and [after](exports/PreSync-After/Directory-Objects.csv) | AD snapshots, separate from the Entra export history. |

The IdFix schema warning excluded proxyAddresses from analysis. I checked that attribute separately.

## Duplicate attribute test

I assigned the same SMTP alias to Tanmay and Shyamali. The [Application log](screenshots/duplicate-event-error.png) recorded ADSync Event 6941. Connect Health reported [one duplicate](screenshots/duplicate-health-count.png) and [identified both users](screenshots/duplicate-health-error.png) in steps 151 and 152.

I removed the alias from Tanmay. The [AD query](screenshots/duplicate-ad-corrected.png) returned only Shyamali (step 154). A [separate Connect Health report](screenshots/duplicate-health-separate-service.png) showed zero duplicates for `hybrididentity1.onmicrosoft.com`. This does not confirm clearance for `hybrididentity.onmicrosoft.com`. [Compare the two services](../docs/duplicate-attribute-test.md#cloud-result-and-evidence-limitation).

## Scope deletion and recovery

The evidence follows the order of the operations. The Deleted users screenshot appears earlier in the source log than the export that caused it.

| Stage | Lab step | Evidence |
| --- | --- | --- |
| Baseline | 155 | [Original Entra Object ID](screenshots/scope-object-id-before.png) |
| Move out of scope | 163 | [AD location in ExcludedFromSync](screenshots/scope-excluded-ou.png) |
| Pending cloud change | 169 | [Pending Delete for Scope_Test](screenshots/scope-pending-delete.png) |
| Export deletion | 171 | [Successful export with one deletion](screenshots/scope-deletion-export.png) |
| Cloud result | 168 | [Deleted users entry and scheduled permanent deletion](screenshots/scope-deleted-user.png) |
| Move back into scope | 172 | [AD location in HybridSyncPilot](screenshots/scope-return-ou.png) |
| Return export | 183 | [Successful export with one add](screenshots/scope-recovery-export.png) |
| Confirmation | 184 | [Entra Delta Import](screenshots/scope-confirming-import.png) |
| Identity comparison | 185 | [Matching Object ID](screenshots/scope-object-id-after.png) and [Disabled status](screenshots/scope-account-status.png) |

The [recovery report](../docs/scope-deletion-recovery.md) explains the import needed before retrying synchronization. The later profile establishes identity continuity. It does not show a successful post-recovery sign-in.

## Script validation

| Script | Recorded result (step 188) |
| --- | --- |
| [Get-SyncStatus.ps1](../scripts/Get-SyncStatus.ps1) | [Service and scheduler](screenshots/sync-status-output.png): ADSync running, scheduler enabled, no cycle in progress. |
| [Get-ScopeObjects.ps1](../scripts/Get-ScopeObjects.ps1) | [OU inventory](screenshots/ou-inventory-output.png) and [exported CSV](exports/ou-scope-inventory-20261221-212354.csv): seven users in the selected OU, not an export count. |
| [Start-DeltaSync.ps1](../scripts/Start-DeltaSync.ps1) | [Request accepted](screenshots/delta-sync-request.png). See the completed operations below. |

**Step 189.** The [Operations history](screenshots/delta-sync-completed.png) shows six successful runs. Both `corp.local` and `hybrididentity1.onmicrosoft.com - AAD` completed Delta Import, Delta Synchronization and Export. The newest run is at the top.

[Return to the project](../README.md)
