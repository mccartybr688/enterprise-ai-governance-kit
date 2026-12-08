# 2. Microsoft 365 Copilot oversharing readiness plan

Microsoft 365 Copilot grounds its answers in Microsoft 365 data the user already has permission to access. Microsoft's own deployment blueprint calls oversharing one of the most common risks when deploying Copilot and recommends a phased **Pilot → Deploy → Operate** approach. This plan follows that structure and adds the checks I'd run as the admin.

> Licensing note: Microsoft states that SharePoint Advanced Management (SAM) is included with Microsoft 365 Copilot licenses. Some Purview features (for example DSPM for AI and certain DLP capabilities) depend on your Microsoft 365 / Purview licensing. Confirm against your tenant before planning around a feature.

## Phase 1: Pilot (small group, limited content)

| Step | Tool | What it does |
|---|---|---|
| Find overshared sites | SAM data access governance / permission state reports; Purview oversharing assessments; `Get-AiOversharingReport.ps1` | Lists sites and files shared with Everyone, org-wide links or Anyone links |
| Find sensitive content | Purview Content Explorer (sensitive information types) | Shows where salaries, SSNs, bank details, health data live |
| Limit what Copilot can search (optional) | **Restricted SharePoint Search** | Limits org-wide search and Copilot to an allowed list of sites during the pilot |
| Pick the pilot group | Entra ID group + group-based licensing | Copilot licenses follow a group, so removing someone from the group removes the license |

## Phase 2: Deploy (broad rollout)

| Step | Tool | What it does |
|---|---|---|
| Hide high-risk sites from Copilot right away | **Restricted Content Discovery (RCD)** | Keeps a site's content out of Copilot and org-wide search **without changing who can open it**, which buys time for cleanup |
| Lock a site to the right people | **Restricted Access Control (RAC)** | Only members of named groups can access the site, regardless of older sharing |
| Have owners clean up | **Site access reviews** (SAM) | Asks site owners to review and remove excess permissions |
| Label sensitive content | Purview **sensitivity labels** (with auto-labeling where licensed) | Labels travel with the file; encrypted labels also require the user to have the right usage rights for Copilot to use the content |
| Keep labeled content out of answers | Purview **DLP policy for the Microsoft 365 Copilot location** | Prevents items with chosen sensitivity labels from being used in Copilot responses (check current feature status in Microsoft's docs) |
| Fix defaults | SharePoint admin center sharing settings | Default sharing link set to *Specific people*; limit or disable *Anyone* links |

## Phase 3: Operate (ongoing)

- Review AI activity and risky prompts in **Purview DSPM for AI** (where licensed).
- Re-run the oversharing report monthly; track High findings to zero.
- Retire inactive sites (SAM inactive site policy) so stale content stops showing up.
- Fold the checks into onboarding/offboarding and new-site creation, so new sites start private and labeled.

## What I check before calling a site "ready"

- [ ] No *Anyone* links on files with sensitive information
- [ ] No *Everyone* / *Everyone except external users* grants on HR, finance, legal or executive sites
- [ ] Site has at least two current owners
- [ ] Sensitive libraries carry a sensitivity label
- [ ] Site is either cleaned up, or temporarily under RCD until it is

## Sources

- Microsoft Learn: [Prevent oversharing in Microsoft 365 Copilot: deployment blueprint](https://learn.microsoft.com/en-us/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)
- Microsoft Learn: [Get ready for Microsoft 365 Copilot and agents with SharePoint Advanced Management](https://learn.microsoft.com/sharepoint/sharepoint-copilot-best-practices)
- Microsoft Learn: [Learn about the Microsoft 365 Copilot DLP policy location](https://learn.microsoft.com/purview/dlp-microsoft365-copilot-location-learn-about)
- Microsoft Learn: [Microsoft Purview protections for Microsoft 365 Copilot](https://learn.microsoft.com/en-us/purview/ai-m365-copilot)
- Microsoft Learn: [Learn about DSPM for AI](https://learn.microsoft.com/en-us/purview/dspm-for-ai)
