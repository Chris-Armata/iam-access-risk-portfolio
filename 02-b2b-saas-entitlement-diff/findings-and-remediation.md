# Case #2: Cloud-Native B2B SaaS Entitlement Diff & Service Account Audit

## Executive Context
- **Organization:** Orbit SaaS (synthetic 22-person B2B software company).
- **Scope:** Production, Staging, and Sandbox role assignments across human staff, contractors, and non-human service accounts.
- **Source Dataset:** `synthetic-saas-entitlements.csv`
- **Automated Triage Output:** `../out/saas-case2-findings.csv`

## Prioritized Findings & Risk Register

| ID | Principal | Type / Team | Severity | Control Gap | Remediation & Verification Proof |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `S-2004` | `svc-legacy-export` | ServiceAccount / Analytics | **Critical** | **AC-2 / AC-6 / CM-3:** Orphaned (`UNASSIGNED`), `Prod_FullAccess` instead of `Analytics_ReadOnly`, dormant >90 days (`2026-07-11`), no ticket. | Rotate/disable API key, confirm dependencies with Platform lead, decommission account. **Proof:** Key revocation log + updated CSV diff. |
| `S-2001` | `e.williams@orbit-saas.example` | Human / Support | **Critical** | **AC-6 / CM-3:** Approved for `Support_ReadOnly`, holds `Prod_Admin` with no approval ticket. | Downgrade to `Support_ReadOnly`, review admin actions taken during drift window. **Proof:** Role diff + ticket sign-off. |
| `S-2005` | `l.garcia@orbit-saas.example` | Human / Sales | **Critical** | **AC-6 / CM-3:** Sales role holding `Prod_DB_Read` in Production without ticket. | Revoke `Prod_DB_Read`; route customer reporting requests through BI/read-replica views. **Proof:** Updated entitlement export. |
| `S-2006` | `m.bello@orbit-saas.example` | Human / Engineering | **Critical** | **AC-6:** Approved for `Prod_Deploy_JIT`, holds `Prod_Deploy_Standing`. | Convert standing deploy rights back to time-bound JIT approval workflow. **Proof:** Workflow policy + role export. |

## Interview Defense Notes
- **Why compare `ApprovedRole` vs. `ActualRole`:** Audits fail when teams only look at *who has access*. Comparing actual entitlements against the baseline role matrix proves **privilege creep** immediately.
- **Why `S-2004` is high risk:** Non-human service accounts rarely trigger HR offboarding alerts. An orphaned, over-privileged key sitting idle for 5+ months is a classic breach path in small SaaS environments.
