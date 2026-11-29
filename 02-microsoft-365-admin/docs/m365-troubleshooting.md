# Common Microsoft 365 Tickets

[← Back to M365 project](../README.md)

## "I'm not getting MFA prompts / got a new phone"

1. Verify identity with the approved method.
2. Entra admin → Users → user → **Authentication methods** → delete the old Authenticator entry (or *Require re-register MFA*).
3. Have the user go to `https://aka.ms/mysecurityinfo` and register the new phone.
4. If they're locked out entirely, issue a **Temporary Access Pass** (time-limited) so they can register.

## "Outlook keeps asking for my password"

1. Check the account isn't locked or blocked in the admin center, and sign-in logs show no Conditional Access failures.
2. Close Outlook → **Credential Manager** → remove entries starting with `MicrosoftOffice` / `outlook.office365.com`.
3. Windows Settings → Accounts → **Access work or school** — make sure the account is connected.
4. Still failing: create a new Outlook profile (Control Panel → Mail → Show Profiles → Add).
5. Run **Microsoft Support and Recovery Assistant (SaRA)** for Outlook if needed.

## "I didn't receive an email"

1. Check Junk, Focused/Other, and **inbox rules** (rules that move or forward mail).
2. Run a message trace in Exchange admin → Mail flow → Message trace (or `Get-MessageTraceV2`).
3. Status *Delivered* → look in the mailbox; *FilteredAsSpam* / *Quarantined* → check **Microsoft Defender → Quarantine**; *Failed* → read the NDR code.
4. Check mailbox isn't full: `Get-EXOMailboxStatistics <upn> | Select TotalItemSize`

## "I can't access the shared mailbox"

1. Confirm the request is approved by the mailbox owner.
2. Check permissions: `Get-MailboxPermission accounts@contoso.onmicrosoft.com`
3. Permission just added? AutoMapping can take up to 60 minutes; restart Outlook.
4. Still missing: add manually via File → Account Settings → More Settings → Advanced → Add.

## Suspected compromised account

Signs: user reports odd emails sent, MFA prompts they didn't request, sign-ins from unusual countries.

1. **Block sign-in** and **reset password**.
2. **Revoke sessions:** `Revoke-MgUserSignInSession -UserId <upn>`
3. Review **sign-in logs** (Entra → Sign-in logs) for location/IP.
4. Check **inbox rules** and **forwarding**:
   ```powershell
   Get-InboxRule -Mailbox <upn> | Select Name, Enabled, ForwardTo, RedirectTo, DeleteMessage
   Get-Mailbox <upn> | Select ForwardingSmtpAddress, DeliverToMailboxAndForward
   ```
5. Remove unknown MFA methods; re-register with the user.
6. Escalate to Security per the incident process; record timeline in the ticket.

## OneDrive not syncing

1. Check the OneDrive icon status (paused, signed out, red X).
2. Check storage quota and file path length (over 400 characters fails) and invalid characters.
3. Reset OneDrive: `%localappdata%\Microsoft\OneDrive\onedrive.exe /reset` then start it again.
