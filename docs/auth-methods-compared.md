# Authentication methods compared

This lab started with a **Custom Entra Connect installation using PHS** and later changed the password sign-in method to **PTA**. Seamless SSO was configured for a domain-joined client. Step references below refer to the lab log described in the [evidence index](../evidence/evidence-index.md).

## Where password validation happens

| Method | Validation path | On-premises dependency |
| --- | --- | --- |
| Password hash synchronization | Entra validates the submitted password using synchronized, derived password-hash data. Plaintext passwords are not synchronized. | A live DC connection is not required for each cloud password sign-in. Changes still need a working synchronization path. |
| Pass-through authentication | An authentication agent submits the credential validation to on-premises AD. The DC's result returns through the agent to Entra. | New password authentications need an available agent, its cloud connection and a reachable DC. |
| Seamless SSO | The browser supplies an AD-issued Kerberos service ticket, which Entra validates. No new password submission is needed for that SSO transaction. | Obtaining a fresh service ticket needs DC connectivity. A valid existing ticket or session can affect what a test observes. |

Sources: [PHS](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-password-hash-synchronization), [PTA](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-pta-how-it-works), and [Seamless SSO](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sso-how-it-works).

Seamless SSO works alongside PHS or PTA. It improves the sign-in experience and does not remove MFA or Conditional Access requirements.

## Configuration and observations

| Source evidence | Recorded observation |
| --- | --- |
| [Steps 48 to 65](../evidence/screenshots/connect-installation-phs.png) | Custom installation with PHS; this differs from the initial Express-settings plan. |
| Steps 98-100 | PTA enabled/configured, followed by Alice's password sign-in and authentication details identifying PTA. The configuration view also showed PHS and Seamless SSO enabled. |
| Steps 116-119 | Intranet Zone policy, Edge InPrivate authentication setting and applied user policy. |
| Steps 136-137 | Alice's My Apps dashboard and the Kerberos service ticket for `HTTP/autologon.microsoftazuread-sso.com`. |
| Steps 140-142 | Additional Windows identity/ticket and Entra sign-in-log checks. |

The selected user policy was `Hybrid-Seamless-SSO`, applied to `CORP\alice`. The final configuration evidence included:

- `https://autologon.microsoftazuread-sso.com` assigned to Local Intranet zone value `1`.
- **Intranet Zone: Allow updates to status bar via script** enabled.
- Edge `AmbientAuthenticationInPrivateModesEnabled` set to `1`, with the policy shown as applied.

I corrected the earlier Internet Zone setting and kept the final Intranet Zone policy enabled.

## What the SSO evidence establishes

Applied policy, a ticket and the signed-in dashboard provide supporting evidence for the SSO setup. The password-entry sequence in step 120 is a password sign-in test, not proof of a password-free journey. The screenshots show the session and the ticket, but they do not show every browser prompt.

The recorded tenant-specific URL was `https://myapps.microsoft.com/hybrididentity.site`. Microsoft also supports testing with a tenant's `onmicrosoft.com` domain; that suffix does not inherently prevent Seamless SSO. See the [SSO quickstart](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sso-quick-start).

## Outage behavior and fallback

With PHS, cloud password sign-in can continue using the last synchronized data during an on-premises outage. New password and account changes cannot reach Entra while the necessary synchronization path is unavailable.

With PTA, losing every usable agent or DC connection prevents new password validations through that path. A healthy remaining agent can continue to serve requests. Existing sessions and successful SSO transactions should not be mistaken for a fresh PTA password check.

**PTA does not automatically fail over to PHS.** Password hashes must be synchronized in advance for a planned PHS fallback, and an administrator must deliberately switch the sign-in method using Entra Connect. This is a documented recovery option, not an outage experiment performed in this lab. [Microsoft authentication guidance](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/choose-ad-authn).

## Related material

- [Written walkthrough](../README.md#walkthrough)
- [Authentication screenshots](../evidence/evidence-index.md#authentication-and-configuration)
- [Repository overview](../README.md)
