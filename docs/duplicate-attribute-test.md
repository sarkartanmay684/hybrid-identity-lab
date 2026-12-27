# Duplicate proxy-address experiment

This experiment assigned the same SMTP proxy address to **Tanmay** and **Shyamali**:

```text
smtp:day4-collision@hybrididentity.site
```

The tested attribute was `proxyAddresses`. A separate duplicate-UPN experiment is not claimed.

## Observed conflict and correction

| Lab step | Observation |
| --- | --- |
| 148 | Shared alias assigned for the collision experiment. |
| 149-150 | Export and event-log investigation. |
| 151 | ADSync Event ID `6941` with `AttributeValueMustBeUnique`. |
| 152 | Connect Health reported `QuarantinedAttributeValueMustBeUnique`. |
| 153 | The alias was removed from Tanmay, retaining Shyamali as its intended owner. |
| 154 | The AD query returned only Shyamali. The two Connect Health reports below show different service names. |

The fix changed the conflicting AD attribute. It did not require deleting either user or changing an identity anchor.

## AD verification

The recorded verification used this read-only query:

```powershell
Import-Module ActiveDirectory

Get-ADObject `
    -LDAPFilter '(proxyAddresses=smtp:day4-collision@hybrididentity.site)' `
    -SearchBase 'DC=corp,DC=local' `
    -Properties proxyAddresses |
    Format-List Name, ObjectClass, DistinguishedName, proxyAddresses
```

The output identified **Shyamali**, a user at:

```text
CN=Shyamali,OU=HybridSyncPilot,DC=corp,DC=local
```

The later query therefore supports one owner of this alias in the queried AD domain at that time. It does not enumerate cloud-only recipients or every possible source of a tenant conflict.

## Cloud result and evidence limitation

Connect Health [identified both users](../evidence/screenshots/duplicate-health-error.png) during the conflict. These reports show two distinct service labels:

| Report | Connect Health service | Duplicate Attribute |
| --- | --- | ---: |
| [Original conflict](../evidence/screenshots/duplicate-health-count.png) | `AadSyncService-hybrididentity.onmicrosoft.com` | 1 |
| [Separate check](../evidence/screenshots/duplicate-health-separate-service.png) | `AadSyncService-hybrididentity1.onmicrosoft.com` | 0 |

The [AD query](../evidence/screenshots/duplicate-ad-corrected.png) confirms that only Shyamali retained the alias in the queried domain. The second service name contains an additional `1`. Its zero count cannot establish that the conflict cleared on the original service. The [Operations history](../evidence/screenshots/delta-sync-completed.png) also shows the connector with the additional `1`.

## Why a successful export is insufficient

Microsoft Entra duplicate-attribute resiliency can quarantine a conflicting SMTP value while allowing the rest of the object to provision or update. A successful export is therefore not sufficient proof that the alias was accepted. Microsoft also describes a background recheck for resolved conflicts. See [duplicate-attribute resiliency](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-syncservice-duplicate-attribute-resiliency).

IdFix's schema warning listed `proxyAddresses` among attributes not analyzed. Its empty after-result cannot replace the AD alias query and the relevant cloud reporting.

## Evidence

The [evidence index](../evidence/evidence-index.md#duplicate-attribute-test) links Event 6941, the Connect Health details and the follow-up AD check.
