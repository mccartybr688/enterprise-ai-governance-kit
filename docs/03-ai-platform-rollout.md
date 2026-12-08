# 3. Rolling out Claude Enterprise or ChatGPT Enterprise

Both platforms follow the same identity-first pattern I've used for any SaaS rollout: connect the identity provider first, provision through groups, then open the doors in stages. Feature names and plan availability change often; confirm against the vendor's current admin docs before you build.

## Before anyone gets a seat

| Decision | Why it matters |
|---|---|
| **SSO** through Okta or Entra ID, with domain verification | One place to enforce MFA and conditional access; offboarding in the IdP ends AI access too |
| **Provisioning: SCIM over just-in-time** | SCIM creates, updates and deactivates accounts from IdP groups. Just-in-time creates users on first login but doesn't clean up after them |
| **Group design** (e.g., `AI-Claude-Pilot`, `AI-Claude-Users`, `AI-Claude-Admins`) | Access and roles follow group membership, so a joiner/mover/leaver change in HR flows through automatically |
| **Admin roles** | Keep owner/admin roles to a small named list; review them quarterly |
| **Data retention** | Set how long chats and projects are kept, in line with your records policy |
| **Training on company data** | Confirm the plan's default (both vendors state business data isn't used for training by default on their enterprise plans) and record it for legal/privacy |
| **Audit and compliance export** | Turn on audit logs and decide where the Compliance API / log export lands (SIEM, eDiscovery, DLP tool) |

## Connectors and agents (level 2)

- Start with connectors **off** and turn them on one at a time, after the [connector review](04-connector-and-mcp-review.md).
- Grant connectors and model or feature access **by group**, not to everyone.
- Decide who may build and share agents, GPTs or Projects org-wide, and require a review before broad sharing.

## Staged rollout

1. **Pilot (2–4 weeks):** 20–50 people across departments, IT and security included. Connectors limited to low-risk sources. Weekly feedback.
2. **Measure:** active users, top use cases, support tickets, license utilization, any DLP or audit hits.
3. **Expand by department:** add groups, not individuals. Publish the acceptable-use policy and a short "what not to paste" guide first.
4. **Operate:** monthly license right-sizing (reclaim inactive seats), quarterly access and admin-role reviews, vendor release-note review before enabling new features.

## Platform notes

**Claude Enterprise (Anthropic)**: SSO/SAML with domain capture, SCIM provisioning, role-based permissions (built-in Owner, Admin and User roles plus custom roles), custom data retention, audit logs, and a Compliance API. Anthropic's admin playbook describes JIT vs. SCIM vs. manual provisioning and recommends a phased rollout. SCIM and audit logs are Enterprise-plan features.

**ChatGPT Enterprise (OpenAI)**: verified domains and SSO configured in the Admin Console, SCIM directory sync, groups with role-based access control, custom data retention, and the Compliance API (now part of OpenAI's Compliance Logs Platform) for audit, SIEM, eDiscovery and DLP workflows. OpenAI's admin quickstart recommends setting up SSO and SCIM before broad onboarding.

## Sources

- Anthropic: [Claude Enterprise administrator guide](https://claude.com/resources/tutorials/claude-enterprise-administrator-guide)
- Anthropic Help Center: [Set up JIT or SCIM provisioning](https://support.claude.com/en/articles/13133195)
- OpenAI: [New compliance and administrative tools for ChatGPT Enterprise](https://openai.com/index/new-tools-for-chatgpt-enterprise)
- OpenAI Help Center: [ChatGPT Enterprise admin quickstart](https://help.openai.com/sr-rs/articles/20001264-chatgpt-enterprise-admin-quickstart)
