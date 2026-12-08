# 1. The AI access model: AI sees what the identity sees

Every enterprise AI tool reaches company data through an identity: the signed-in user, an app registration, or a connector's service account. The AI doesn't get special access. It gets **exactly** what that identity can already reach, and it is very good at finding it.

That is the whole risk in one sentence. A file that was "technically shared with everyone, but nobody would ever find it" used to be safe by obscurity. Once an assistant can search on a user's behalf, obscurity is gone.

## Example: Microsoft 365 Copilot and an overshared salary file

1. Two years ago, someone in HR shared `2027 salary bands.xlsx` with an organization-wide link so a manager could open it.
2. Nobody noticed, because nobody went looking.
3. Copilot is rolled out. An employee asks: *"What are the salary ranges for engineering roles?"*
4. Copilot answers from content the employee **already has permission to open**, and that link gave them permission. The spreadsheet comes back in the answer.

Copilot didn't break any permission. It used the permissions exactly as they were set. The fix is the permissions, not the AI.

## Three levels to scope

| Level | Who it affects | What to scope | Examples |
|---|---|---|---|
| **1. Platform and admin** | The whole organization | Who can administer the AI tool, which features and models are on, data retention, whether data is used for training, audit logging | Admin roles kept to a named few; retention set; audit logs flowing to the SIEM |
| **2. Connectors, agents and apps** | Every user of a connector | What each connector, agent or MCP server can read or do, under which identity, and who may publish new ones | Read-only scopes; a dedicated service account per connector; human approval before any write action; an approval step before an agent is shared org-wide |
| **3. End users and their data** | Each person | What the user can open in the first place: file sharing, group membership, sensitivity labels, DLP | No "Anyone" or org-wide links on sensitive files; labels on HR, finance and legal content; DLP that keeps labeled content out of AI answers |

Leaders own level 1 decisions, IT and security own level 2, and level 3 needs both IT controls and site owners cleaning up their own sharing.

## Rules of thumb

- **Fix access before you add AI.** Run an oversharing review (see [the readiness plan](02-copilot-oversharing-readiness.md) and `scripts/Get-AiOversharingReport.ps1`) before broad rollout.
- **Least privilege for every non-human identity.** Connectors and agents get their own identities, read-only by default, scoped to the data they need. Treat their tokens like any other credential.
- **Humans approve actions; AI drafts them.** An agent can recommend an access change or draft an email; a person approves anything that sends, deletes, grants or pays.
- **Log it.** If you can't answer "who asked what, and what did the AI read to answer it," you can't investigate an incident.
- **Labels travel with the data.** Sensitivity labels and DLP keep protecting a file even when a permission is wrong.
