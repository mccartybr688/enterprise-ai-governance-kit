# Enterprise AI Governance Kit

A practical kit for rolling out AI tools (Microsoft 365 Copilot, Claude Enterprise, ChatGPT Enterprise) without exposing data people were never meant to see. It includes a read-only PowerShell report that finds overshared SharePoint and OneDrive files, plus the rollout plans, checklists and policy template I'd use as the admin.

> **About this project:** I built this as a personal project, with help from Claude, based on 15 years of identity, Microsoft 365 and access-management work. It contains no employer code, tenant names or data. Sample data is made up (Contoso). Vendor features change often, so each doc links to the vendor's own documentation.

## The core idea

**AI sees what the identity sees.** Copilot, Claude and ChatGPT reach company data through a user, an app registration or a connector. They don't get special access; they get exactly the access that identity already has, and they're very good at finding it.

So if a salary spreadsheet was shared with an organization-wide link years ago, Copilot can hand it to anyone who asks the right question. Copilot isn't breaking a rule. The permission was wrong all along, and AI makes it findable.

That means AI governance starts with ordinary access hygiene, scoped at three levels:

| Level | Scope it by |
|---|---|
| **Platform and admin** | Few admins, retention set, training off, audit logs on |
| **Connectors, agents and apps** | Dedicated identities, read-only by default, human approval for any action, review before org-wide sharing |
| **End users and their data** | No Anyone/org-wide links on sensitive files, sensitivity labels, DLP that keeps labeled content out of AI answers |

More in [docs/01-ai-access-model.md](docs/01-ai-access-model.md).

## What's in the kit

| File | What it is |
|---|---|
| [`docs/01-ai-access-model.md`](docs/01-ai-access-model.md) | How AI tools inherit access, the three levels to scope, rules of thumb |
| [`docs/02-copilot-oversharing-readiness.md`](docs/02-copilot-oversharing-readiness.md) | Pilot → Deploy → Operate plan for Microsoft 365 Copilot: Restricted SharePoint Search, Restricted Content Discovery, Restricted Access Control, site access reviews, sensitivity labels, DLP for Copilot, DSPM for AI |
| [`docs/03-ai-platform-rollout.md`](docs/03-ai-platform-rollout.md) | Rolling out Claude Enterprise or ChatGPT Enterprise: SSO, SCIM, group design, roles, retention, audit/compliance export, staged rollout |
| [`docs/04-connector-and-mcp-review.md`](docs/04-connector-and-mcp-review.md) | Checklist for approving a connector, agent or MCP server like any new service account |
| [`docs/05-acceptable-use-policy-template.md`](docs/05-acceptable-use-policy-template.md) | Plain-language acceptable-use policy template |
| `scripts/Get-AiOversharingReport.ps1` | Read-only report of files shared with Anyone links, org-wide links or Everyone groups |

## Oversharing report

```powershell
# PowerShell 7+. No tenant needed: runs against made-up sample data.
./scripts/Get-AiOversharingReport.ps1 -SampleDataPath ./samples/sample-sites.json
```

Sample output:

```
Findings: 4  (High: 3, Medium: 1)

Site    High Medium
----    ---- ------
Finance    2      0
HR Team    1      1
```

Each row in the CSV lists the site, the file, the risk, the reason (for example *Anyone link (view)* or *Granted to 'Everyone except external users'*) and a recommended fix.

| Finding | Risk |
|---|---|
| Anyone link (no sign-in needed) | High |
| Organization-wide link with edit rights | High |
| Granted to *Everyone* or *Everyone except external users* | High |
| Organization-wide view link | Medium |
| Specific-people links and named users or groups | Not flagged |

**Against a real tenant** (read-only, delegated permissions `Sites.Read.All` and `Files.Read.All`):

```powershell
Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
./scripts/Get-AiOversharingReport.ps1 -SiteSearch 'Finance' -MaxItemsPerDrive 500
```

The report only sees what the signed-in account can see, so run it with an account that can read the sites you're reviewing. It never changes a permission, label or setting. Start with one site and a small `-MaxItemsPerDrive`; large tenants should use SharePoint Advanced Management or Purview reports for the full picture and use this for spot checks and explaining the problem to site owners.

Run the tests:

```powershell
./tests/Run-Tests.ps1
```

## Limitations

- Checks file and folder permissions in document libraries; it doesn't read site-level membership, Teams private channels, or Exchange.
- Doesn't read sensitivity labels; pair it with Purview Content Explorer to see which overshared files are also sensitive.
- Delegated sign-in only. For scheduled runs, switch to certificate-based app-only authentication with read-only application permissions.

## Related projects

- [M365 + Okta Lifecycle Toolkit](https://github.com/mccartybr688/m365-okta-lifecycle-toolkit): onboarding and offboarding automation across Entra ID, Exchange Online, Intune and Okta
- [AI Job Search Case Study](https://github.com/mccartybr688/ai-job-search-case-study): how I ran my job search with Claude using scoped access and human approval

## License

MIT
