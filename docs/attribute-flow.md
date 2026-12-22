# Attribute flow and identity anchors

The lab synchronized selected objects from `corp.local` to Entra. The confirmed included OU was `OU=HybridSyncPilot,DC=corp,DC=local`; `ExcludedFromSync` was outside that scope.

## The synchronization stages

| Stage | Purpose in this lab |
| --- | --- |
| AD import | Reads directory changes into the AD connector space. |
| AD connector space | Holds the staged representation read from AD. |
| Synchronization and metaverse | Applies joins, projections, attribute-flow rules and filtering to the internal identity representation. |
| Entra connector space | Holds the target representation and pending Adds, Updates or Deletes. |
| Entra export | Sends pending changes to Entra. |
| Confirming Entra import | Reads the cloud state back and confirms the exported values. |

An import does not itself export a change. Synchronization processes staged data inside the engine, while export communicates changes to the connected directory. A successful export and a confirming import are distinct operations. [Microsoft synchronization architecture](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/concept-azure-ad-connect-sync-architecture).

## Source anchor, Immutable ID and Object ID

Step 63 of the updated installation record identifies **`mS-DS-ConsistencyGuid` as the user source-anchor attribute**.

| Identifier | Meaning |
| --- | --- |
| AD `mS-DS-ConsistencyGuid` | Attribute selected to hold the stable user anchor in this configuration. |
| `sourceAnchor` | The synchronization role of that selected attribute and its value. It is not a user sign-in name. |
| Cloud `onPremisesImmutableId` | Cloud representation used to associate the Entra user with its on-premises identity. For this binary GUID anchor, the representation is Base64-encoded anchor bytes. |
| Entra Object ID / Graph `id` | A separate identifier for the cloud directory object. |
| Connector `cloudAnchor` | In this user's connector record, `User_` followed by the Entra Object ID. |
| Distinguished name | The object's AD location/name. It changes when the object moves between OUs. |
| UPN | The user's sign-in name. It is not the configured stable identity anchor. |

The relationship to document is `mS-DS-ConsistencyGuid` anchor bytes to `onPremisesImmutableId`. Do not substitute the portal's Object ID for the Immutable ID. See [Microsoft Connect design concepts](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/plan-connect-design-concepts).

Moving the same AD object between OUs preserves its source-anchor value. It can still change whether that object is in synchronization scope. Deleting and recreating an AD user is a different operation and was not the recovery used here.

## Actual Scope_Test identifier comparison

| Field | Recorded value |
| --- | --- |
| Cloud Object ID before deletion | `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Connector `cloudAnchor` | `User_209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Object ID in the later cloud Overview | `209f03c7-6d97-46a8-9ce9-61a72cdbd32f` |
| Comparison | **MATCH** |

This compares cloud identity across the documented deletion and recovery sequence. It is not a separate measurement of the AD anchor bytes or a direct before/after comparison of `onPremisesImmutableId`.

The long `CN=...` value at the top of the cloud connector-space properties is its distinguished name. The GUID portion of the displayed `cloudAnchor`, rather than that `CN`, matches the portal Object ID in this evidence.

## Confirming imports during recovery

The recovery encountered an error about an unconfirmed cloud change. Step 178 records an Entra Delta Import before synchronization was retried. The later successful return export in step 183 was followed by a confirming Entra Delta Import in step 184.

These observations illustrate why importing the cloud state belongs to the synchronization process. A pending operation and an exported operation are different states, and the engine must confirm what the connected directory now contains.

## Reading run history correctly

- An AD import reporting a deletion can mean that an object left the connector's scope. It does not establish that the AD account itself was deleted.
- A successful sync request establishes acceptance, not completed imports, synchronization and exports.
- `Adds = 1` on an export does not, by itself, distinguish restoration from creation of a new cloud identity. The matching Object ID supplies that evidence here.
- The confirming import can be a later import. Do not infer an after-export import from a screenshot that only shows an earlier import.
- An OU inventory lists AD objects. It does not evaluate all synchronization rules or prove cloud export.

The [scope recovery report](scope-deletion-recovery.md) supplies the full event sequence. The [evidence index](../evidence/evidence-index.md) identifies the corresponding captures.

