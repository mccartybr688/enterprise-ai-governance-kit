# 4. Connector, agent and MCP server review checklist

Use this before turning on any connector (SharePoint, Google Drive, Slack, Jira, a CRM) or MCP server for an enterprise AI platform. A connector is a new non-human identity with access to company data; review it the way you'd review a new service account.

## Identity and scope

- [ ] **Whose access does it use?** Delegated (acts as the signed-in user, sees only what they can see) is safer than application-level access (sees everything the app was granted).
- [ ] **Minimum scopes.** Read-only unless a write action is the reason it exists. List the exact scopes or API permissions.
- [ ] **Dedicated identity.** Its own app registration or service account, not a person's account. Owner and backup owner named.
- [ ] **Credential handling.** Tokens and secrets live in a vault or the platform's secret store, never in a prompt, a config file in a repo, or a shared doc. Rotation date set.
- [ ] **Data boundaries.** Which sites, channels, projects or record types it can reach. Exclude HR, legal, finance and executive spaces unless there's a reviewed reason.

## Actions

- [ ] Does it only **read**, or can it **write, send, delete, share or grant access**?
- [ ] Any write action requires a **human approval** step in the workflow.
- [ ] High-impact actions (sending external email, changing permissions, deleting data) are off or limited to a small group.

## Visibility

- [ ] Its calls show up in **audit logs** (platform audit log, IdP sign-in logs, or the target system's logs).
- [ ] Someone knows how to **turn it off** quickly, and that's written in the runbook.

## Rollout

- [ ] Enabled for a **pilot group** first, by group membership.
- [ ] Tested with prompts that try to reach data the pilot users shouldn't see.
- [ ] Reviewed again after any vendor change to the connector's scopes or behavior.

## Approval

| Item | Answer |
|---|---|
| Connector / server name | |
| Business owner | |
| Technical owner | |
| Identity and scopes | |
| Data in scope / excluded | |
| Write actions and approval step | |
| Logging location | |
| Approved by (IT / Security) and date | |
| Next review date | |
