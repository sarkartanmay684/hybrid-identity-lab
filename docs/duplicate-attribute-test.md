# Duplicate proxy-address experiment

This experiment assigned the same SMTP proxy address to **Tanmay** and **Shyamali**:

```text
smtp:day4-collision@hybrididentity.site
```

The tested attribute was `proxyAddresses`. A separate duplicate-UPN experiment is not claimed.

## Observed conflict and correction

| Updated source-log step | Observation |
| --- | --- |
| 148 | Shared alias assigned for the collision experiment. |
| 149-150 | Export and event-log investigation. |
| 151 | ADSync Event ID `6941` with `AttributeValueMustBeUnique`. |
| 152 | Connect Health reported `QuarantinedAttributeValueMustBeUnique`. |
| 153 | The alias was removed from Tanmay, retaining Shyamali as its intended owner. |
| 154 | The later AD query returned Shyamali as the only match. A separate Health capture displayed zero duplicate errors, with the evidence limitation below. |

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

Connect Health [identified both accounts](../evidence/screenshots/duplicate-health-error.png) during the original failure. A December screenshot showed zero duplicate attributes, but its tenant label was edited. I excluded it because it cannot establish that the same service cleared the error.

The [December query](../evidence/screenshots/duplicate-ad-corrected.png) supports the correction in AD. Clearance in the original cloud tenant remains unverified.

## Why a successful export is insufficient

Microsoft Entra duplicate-attribute resiliency can quarantine a conflicting SMTP value while allowing the rest of the object to provision or update. A successful export is therefore not sufficient proof that the alias was accepted. Microsoft also describes a background recheck for resolved conflicts. See [duplicate-attribute resiliency](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-syncservice-duplicate-attribute-resiliency).

IdFix's schema warning listed `proxyAddresses` among attributes not analyzed. Its empty after-result cannot replace the AD alias query and the relevant cloud reporting.

## Evidence

The [evidence index](../evidence/evidence-index.md#duplicate-attribute-test) links Event 6941, the Connect Health details and the follow-up AD check.
