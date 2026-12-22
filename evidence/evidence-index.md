# Evidence index

This index maps the selected evidence to suggested repository filenames. The Markdown package contains this index, not the screenshot images, CSV exports, scripts or recording. Add those existing files separately.

Source step numbers refer to **Hybrid Identity_Final and check for edits(2).docx**. Use the original captures when publishing. Filenames below are suggestions; if an actual filename differs, update the relevant reference rather than changing the evidence.

## Capture context

| Capture group | Context |
| --- | --- |
| September 2026 | Original configuration and scope deletion/recovery sequence associated with `hybrididentity.onmicrosoft.com`. |
| 20 December 2026 | Three-user IdFix UPN correction sequence and later AD duplicate-owner query. |
| 21 December 2026 | IdFix after-export dialog, script outputs and completed synchronization Operations. |
| Later Health result | Zero duplicate errors are displayed, but the document copy has an edited tenant label. Original tenant/service context is needed before using it as same-tenant resolution proof. |

Keep the capture date, operation time and Health Last sync time distinct. A remote server and local desktop can display different clocks. Use the operation timestamp and label its timezone only when known. Do not use an uploaded image's filename date as the test date.

## Authentication and configuration

Store these files in `evidence/screenshots/`.

| Suggested filename | Source | Caption / purpose |
| --- | --- | --- |
| `domain-verified.png` | Domain verification sequence | Custom domain shown as verified in the tenant used for that capture. |
| `connect-installation-phs.png` | Steps 46-63 | Actual Custom installation with PHS. |
| `source-anchor.png` | Step 63 | User source anchor is mS-DS-ConsistencyGuid. |
| `ou-filtering.png` | Step 72 | HybridSyncPilot included; TestUsers no longer selected in the final scope. |
| `connect-authentication-status.png` | Step 98 | Recorded PHS, PTA and Seamless SSO configuration status. |
| `pta-signin-details.png` | Step 100 | Authentication details identifying PTA for Alice's password sign-in. |
| `sso-intranet-policy.png` | Step 116 | Saved Intranet Zone policy enabled. |
| `sso-applied-policy.png` | Step 118 | CORP\alice and Hybrid-Seamless-SSO in applied user policies. |
| `sso-edge-policy.png` | Step 119 | AmbientAuthenticationInPrivateModesEnabled applied in Edge. |
| `sso-myapps.png` | Step 136 | My Apps loaded as Alice; pair with the video to establish the password-free journey. |
| `sso-kerberos-ticket.png` | Step 137 or the later ticket check | HTTP/autologon.microsoftazuread-sso.com ticket in Alice's Windows session. |

## IdFix

| Suggested path | Source / date | Purpose |
| --- | --- | --- |
| `screenshots/idfix-before.png` | Steps 23-24, December three-user result | Anuj, Charles and Shyamali with TopLevelDomain findings. |
| `screenshots/idfix-corrections-complete.png` | Step 25, 20 December | Three corrected UPNs with actions marked COMPLETE. |
| `screenshots/idfix-after.png` | Original empty-result capture in step 25, 20 December | Result after the recorded correction/query sequence. |
| `screenshots/idfix-after-export.png` | December capture in step 26, 21 December | After-export dialog naming IdFix_After_UPN.csv. |
| `exports/IdFix_Before_UPN.csv` | Actual saved before-export file | Machine-readable original findings. |
| `exports/IdFix_After_UPN.csv` | Actual saved after-export file | After-result export. Upload the CSV itself, not only the Save dialog screenshot. |

The IdFix UPN correction activity is complete in the supplied sequence. The empty result is limited to the attributes analyzed; the schema warning excluded attributes including proxyAddresses. Keep the September empty-result screenshot separate if retained as historical context. It is not the December after-result.

## Duplicate attribute test

| Suggested filename under `screenshots/` | Source | Caption / purpose |
| --- | --- | --- |
| `duplicate-event-error.png` | Step 151 | ADSync Event 6941 and AttributeValueMustBeUnique. |
| `duplicate-health-error.png` | Step 152 | QuarantinedAttributeValueMustBeUnique and the actual affected service/tenant. |
| `duplicate-alias-removed.png` | Step 153 | Conflicting alias removed from Tanmay. |
| `duplicate-ad-corrected.png` | Step 154 | AD domain query returns Shyamali as the sole owner of the tested alias. |
| `duplicate-health-cleared.png` | Original Health capture to accompany step 154 | Use the unedited service name and exact displayed Last sync time. Same-tenant resolution is not established by the edited-label copy. |

If the clean Health capture belongs to a different tenant, label it as a separate clean-state check. Preserve that distinction in [the report](../docs/duplicate-attribute-test.md).

## Scope deletion and recovery

| Suggested filename under `screenshots/` | Source | Caption / purpose |
| --- | --- | --- |
| `scope-object-id-before.png` | Original Scope_Test cloud profile / baseline evidence | Original Object ID used for the later comparison. |
| `scope-pending-delete.png` | Step 169 | One pending Delete; object properties identify Scope_Test. |
| `scope-deletion-export.png` | Step 171 | Successful Entra export with Deletes = 1. |
| `scope-deleted-user.png` | Deleted users image under step 168 | Place after the deletion export in the narrative. Preserve the displayed deletion and permanent-deletion dates. |
| `scope-unconfirmed-change-import.png` | Step 178 | Entra import before retrying synchronization during recovery. |
| `scope-recovery-export.png` | Step 183 | Successful Entra return export with Adds = 1. |
| `scope-confirming-import.png` | Step 184 | Entra Delta Import confirming the return export. |
| `scope-object-id-after.png` | Step 185 | Same Object ID in the later Overview. Caption the Disabled status separately. |
| `scope-removed-from-deleted-users.png` | Step 186 | Scope_Test absent from Deleted users after recovery. |

The Object ID comparison is `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` before and after recovery. The [recovery report](../docs/scope-deletion-recovery.md) explains what that establishes.

## Script validation

| Suggested path | Source | Recorded observation |
| --- | --- | --- |
| `screenshots/sync-status-output.png` | Step 188 | ADSync Running, SyncCycleEnabled True, SchedulerSuspended False, StagingModeEnabled False, SyncCycleInProgress False; no connector running at the snapshot. |
| `screenshots/ou-inventory-output.png` | Step 188 | Seven objects returned; CSV saved and Test-Path returned True. |
| `screenshots/delta-sync-request.png` | Step 188 | WhatIf preview and accepted request at 2026-12-21T21:31:40Z. |
| `screenshots/delta-sync-completed.png` | Original Operations capture for step 189 | Corresponding imports, synchronizations and exports show success. Preserve original connector names. |
| `exports/ou-scope-inventory-20261221-212354.csv` | Actual saved inventory file | OU-scope inventory, not a successful-export report. Keep the actual filename if it differs. |

The inventory listed Alice, Anuj, Bob, Charles, Scope_Test, Shyamali and Tanmay. The initial missing-folder export error was corrected; it is not a pending script failure.

## Caption and order corrections

1. **Step 25:** replace the two Edited composite images with original captures. Keep the original COMPLETE and after-result evidence.
2. **Step 26:** separate the September image from the December after-export capture, or omit the older image from the December narrative.
3. **Step 115:** describe the earlier Internet Zone correction. Keep the final Intranet Zone policy enabled as recorded in step 116.
4. **Step 154:** replace the Edited tenant label copy. Do not infer tenant continuity from the altered label.
5. **Step 168:** place the Deleted users image after the deletion export in step 171.
6. **Step 170:** use this caption: “Entra connector-space object, Import tab. The view shows Scope_Test's imported representation; it does not by itself establish a pending restoration export.”
7. **Step 189:** use the original Operations capture instead of the Edited connector names copy.

These are publication corrections. They do not require repeating the completed IdFix corrections, script tests or deletion experiment.

## Linking evidence after upload

After an image exists in the repository, a document inside `docs/` can embed it with:

```markdown
![Successful Entra deletion export with Deletes = 1](../evidence/screenshots/scope-deletion-export.png)
```

Keep original evidence privately. Publish selected copies with passwords, MFA enrollment QR codes and other credentials excluded. If identifiers are redacted, make the redaction obvious rather than substituting a different factual value.

