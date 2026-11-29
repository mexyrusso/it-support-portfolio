# Incident Lifecycle

[← Back to incident management](../README.md)

```text
 Identify → Log → Categorize → Prioritize → Diagnose → Escalate? → Resolve → Confirm → Close
                                                ↑______________________|
```

| Stage | What I do | What "good" looks like |
|---|---|---|
| **Identify** | Call, email, chat, portal or monitoring alert | Every request becomes a ticket — even quick fixes |
| **Log** | Record user, contact info, device, exact error, when it started, what changed | Another tech could reproduce it from the ticket alone |
| **Categorize** | Incident (something broken) vs. service request (something new) vs. question; set category (Hardware / Software / Network / Account / Email) | Correct category = correct queue and good reports |
| **Prioritize** | Use the [priority matrix](priority-matrix.md) | Priority set by impact and urgency, not who's asking |
| **Diagnose** | Check KB / known errors, then troubleshoot; add work notes as I go | Each step and its result is in the ticket |
| **Escalate** | Functional (to a specialist team) or hierarchical (to a manager, for P1/P2 or SLA risk) | Escalation note includes symptoms, scope, steps tried, logs |
| **Resolve** | Apply fix or workaround | Resolution note in plain words; root cause if known |
| **Confirm** | Contact user to confirm it works | User agrees, or ticket auto-closes after 3 business days with no reply (after 2 follow-ups) |
| **Close** | Set closure code; link KB article; flag for problem management if repeated | Repeat issues are linked so a problem ticket can be raised |

## Incident vs. problem vs. change

| | Incident | Problem | Change |
|---|---|---|---|
| **Goal** | Get the user working again, fast | Find and remove the root cause | Make a planned change safely |
| **Example** | "Outlook crashes" — fixed with a repair | 40 Outlook crashes this month — root cause is a faulty add-in | Remove the add-in from all PCs via Intune, with approval and a rollback plan |

## Major incident (P1) checklist

1. Confirm scope (how many users / which service) and raise **P1**
2. Notify the on-call lead / IT manager immediately
3. Open a bridge (Teams call) and assign an **incident lead** and a **communications lead**
4. Send the first [outage notice](../templates/outage-notice-template.md) within **15 minutes**
5. Update every **30 minutes** even if there's no change
6. When resolved: confirm with users, send resolution notice
7. Schedule a [post-incident review](../templates/post-incident-review-template.md) within **5 business days**
