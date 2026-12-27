# OU scope deletion and recovery

The September 2026 experiment moved an existing synchronized AD user outside the selected OU, exported the resulting cloud deletion, and recovered the user by returning the same AD object to scope.

## Test configuration

| Item | Value |
| --- | --- |
| AD domain | `corp.local` |
| Included OU | `OU=HybridSyncPilot,DC=corp,DC=local` |
| Excluded OU | `OU=ExcludedFromSync,DC=corp,DC=local` |
| User sAMAccountName | `scope-test` |
| Display name | `Scope_Test` |
| Tenant used for the historical sequence | `hybrididentity.onmicrosoft.com` |
| Cloud Object ID | `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |

The AD account was moved, not deleted and recreated. Under the configured filtering, leaving the selected OU removed it from synchronization scope. Microsoft documents that filtering out a previously synchronized user can delete its Entra representation. [Filtering guidance](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-configure-filtering).

## Recorded sequence

The [screenshot sequence](../evidence/evidence-index.md#scope-deletion-and-recovery) follows the operations in order. Step numbers refer to the original lab log.

| Stage | Source evidence | Result |
| --- | --- | --- |
| Baseline identity | Scope_Test cloud profile and connector properties | Original cloud Object ID recorded. |
| Move outside scope | [Step 163, AD check](../evidence/screenshots/scope-excluded-ou.png) | Existing AD object placed in `ExcludedFromSync`. |
| Import and synchronization | Steps 165-167 | AD changes processed and cloud removal staged. |
| Pending deletion | Step 169 | One pending user Delete inspected; properties identify Scope_Test. |
| Deletion export | Step 171 | Entra Export completed with `success` and **Deletes = 1**. |
| Cloud deletion | [Step 168](../evidence/screenshots/scope-deleted-user.png) | Scope_Test appears in Deleted users with deletion and scheduled permanent-deletion dates. |
| Return to scope | Step 172 | Same AD user moved back to `HybridSyncPilot`. |
| Recovery troubleshooting | Steps 173-182, including Entra import at 178 | Unconfirmed cloud change encountered; Entra state imported before retrying synchronization. |
| Return export | Step 183 | Entra Export completed with `success` and **Adds = 1**. |
| Confirming import | Step 184 | Successful Entra Delta Import after the return export. |
| All users and identity comparison | Step 185 | User visible in All users and Object ID comparison **MATCH**. |
| Deleted users check | Step 186 | Scope_Test absent from Deleted users. |
| Scheduler resumed | Step 187 | Scheduling re-enabled and checked. |

The displayed historical deletion time was **28 September 2026, 1:44 AM**. The return export occurred later that day at approximately **7:13 AM**, followed by a confirming import at approximately **7:15 AM**. These are displayed source times; their timezone is not inferred from the separate desktop clock.

Earlier empty pending-export searches and zero-change exports are troubleshooting context. The one-object pending deletion, successful deletion export and Deleted users entry establish the deletion sequence.

## Object ID comparison

| Field | Value |
| --- | --- |
| Original cloud Object ID | `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Historical connector cloudAnchor | `User_209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Object ID in the later Entra Overview | `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Result | **MATCH** |

Together with the deletion/return history, this supports recovery of the original cloud object. The `User_` prefix is part of the connector representation and is not part of the portal Object ID.

The export count **Adds = 1** alone would not prove identity continuity. The matching Object ID provides the additional evidence. The [attribute-flow document](attribute-flow.md) explains how Object ID differs from the source anchor and `onPremisesImmutableId`.

The later Overview showed the user as **Disabled**, with a UPN under `hybrididentity.onmicrosoft.com`. Recovery of the cloud identity is supported; a successful post-recovery user sign-in is not claimed.

## Recovery window

Entra normally retains deleted users for **30 days**. The historical capture displayed deletion on **28 September 2026 at 1:44 AM** and scheduled permanent deletion on **28 October 2026 at 1:44 AM**. The recorded recovery happened the same day as deletion.

An administrator can permanently delete the user earlier. Permanently deleted users cannot be restored. These dates describe the historical test, not a current countdown for the recovered account. [Microsoft user recovery documentation](https://learn.microsoft.com/en-us/entra/fundamentals/users-restore).

## Recovery path demonstrated

1. Preserve the existing AD user and its anchor.
2. Return that user to the included OU.
3. Import the relevant AD changes and synchronize. Where an outstanding cloud change is unconfirmed, import the Entra state before retrying.
4. Inspect the pending return operation and export it.
5. Perform the confirming Entra import.
6. Verify All users, Deleted users and the original cloud Object ID.

Step 170 shows the **Import tab**. Steps 183 to 186 document the return export, confirming import and account checks. See the [evidence index](../evidence/evidence-index.md#scope-deletion-and-recovery) for the capture sequence.
