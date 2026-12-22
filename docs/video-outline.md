# Walkthrough outline

Suggested duration: **4-6 minutes**. This is a recording plan; no recording URL was supplied with the source document. After recording, add the real link to the [README](../README.md#walkthrough).

## Recording sequence

| Approximate time | Show | Explain |
| --- | --- | --- |
| 0:00-0:35 | README topology and configuration | Existing corp.local environment, selected HybridSyncPilot OU, excluded OU and Custom/PHS installation. |
| 0:35-1:20 | Authentication comparison and PTA sign-in details | PHS checks passwords in Entra; PTA uses an agent and AD; Seamless SSO supplies a Kerberos ticket. Explain the deliberate PHS fallback. |
| 1:20-2:10 | Alice's password-free My Apps journey | Connect the Windows identity, fresh browser session and supporting ticket evidence. |
| 2:10-2:50 | Duplicate failure and correction | Shared alias on Tanmay and Shyamali, recorded error, removal from Tanmay and the later sole-owner AD query. Describe the Health tenant-context limitation accurately. |
| 2:50-4:10 | Existing deletion and recovery captures | Pending Delete, successful deletion export, Deleted users, return export, confirming import and matching Object IDs. |
| 4:10-5:00 | Three script files and recorded outputs | Status snapshot, seven-object OU inventory, accepted delta request and successful completed Operations. |

## SSO segment

Use an existing continuous recording if it already shows the required journey. Otherwise, record on CLIENT-01 while signed into Windows as `CORP\alice`:

1. Show the Windows identity with `whoami`.
2. Close existing InPrivate windows and open a fresh InPrivate session.
3. Visit the tenant-specific My Apps URL for the tenant being tested.
4. Show the signed-in Alice account and whether a password was requested. Do not describe a password-entry flow as password-free.
5. Show the supporting ticket check:

```cmd
whoami
klist | findstr /i "autologon"
```

The historical URL was `https://myapps.microsoft.com/hybrididentity.site`. Use it only for the tenant where that domain belongs. Microsoft also documents a tenant-specific `onmicrosoft.com` URL in the [SSO quickstart](https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sso-quick-start).

## Suggested explanation of the two findings

> With PHS, Entra validates the password using synchronized derived data. With PTA, an on-premises agent asks AD to validate it. Seamless SSO can avoid another password prompt by presenting a Kerberos ticket. PTA does not automatically switch to PHS during an outage.

> I moved an existing synchronized user outside the selected OU. Connect staged and exported a cloud deletion even though the AD user still existed. I returned that same AD object to scope and completed the import, synchronization, export and confirmation steps. The matching cloud Object ID supports recovery of the original cloud identity.

## Use the completed evidence

Show the existing deletion/recovery history; the recording does not require another deletion. Use the script output already captured rather than starting another sync solely for the video.

The later recovered account is Disabled, so describe identity recovery without claiming a successful post-recovery sign-in. Keep the September and December capture context clear. Use original evidence with credentials and MFA QR codes excluded from the public recording.

