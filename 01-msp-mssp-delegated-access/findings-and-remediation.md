# Case #1: MSP / MSSP Delegated Admin & Access Risk Review

## Executive Context
- **Organization:** Northstar MSP (synthetic 20-person managed service provider).
- **Scope:** Delegated administrative access across 3 client tenants (`Client-A`, `Client-B`, `Client-C`).
- **Source Dataset:** `synthetic-client-admins.csv` (8 sampled privileged assignments enriched with HR/contractor lifecycle and MFA status).
- **Automated Triage Output:** `../out/msp-case1-findings.csv`

## Prioritized Findings & Risk Register

| ID | Identity | Tenant | Role | Severity | Control Gap | Remediation & Verification Proof |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `A-1002` | `d.mensah@northstar-msp.example` (Contractor) | `Client-B` | Global Administrator (Standing) | **Critical** | **AC-2 / IA-2 / AC-6:** Offboarded `2026-11-10`, signed in `2026-11-22` (12 days post-termination), no MFA. | Immediate revocation of delegated admin + session revoke + account disable. **Proof:** Offboarding ticket + post-change Graph export diff showing removal. |
| `A-1007` | `t.adeyemi@northstar-msp.example` (Contractor) | `Client-A` | User Administrator (Standing) | **Critical** | **AC-2:** Offboarded `2026-10-01`, signed in `2026-10-14` (13 days post-termination). | Revoke `User Administrator` role, disable contractor account, audit any user/password changes between Oct 1–14. **Proof:** Audit log extract + updated CSV export. |
| `A-1001` | `a.okonkwo@northstar-msp.example` (Employee) | `Client-A` | Global Administrator (Standing) | **High** | **AC-6:** Permanent standing `Global Administrator` role. | Convert to **Eligible** (time-bound JIT via PIM where licensed) or separate daily vs. break-glass admin accounts. **Proof:** PIM eligibility screenshot / updated export. |
| `A-1004` | `m.okafor@northstar-msp.example` (Employee) | `Client-C` | User Administrator (Standing) | **High** | **IA-2:** Privileged role without MFA registration. | Enforce Conditional Access requiring phishing-resistant MFA for admin roles; verify registration before restoring access. **Proof:** CA policy + MFA registration report. |
| `A-1005` | `k.balogun@northstar-msp.example` (Contractor) | `Client-B` | Exchange Administrator (Standing) | **Medium** | **AC-2:** Dormant >60 days (last sign-in `2026-08-03`). | Confirm business need with engagement manager; revoke standing role if inactive. **Proof:** Access review sign-off + export diff. |

## Interview Defense Notes
- **Why `A-1002` is Critical:** It compounds *three* failures simultaneously—an offboarded external contractor, a post-termination sign-in on `Client-B`, and standing `Global Administrator` privileges with no MFA.
- **Why a Graph export alone isn't enough:** Raw role assignments only show GUIDs and role names; enriching with HR status (`EmploymentStatus`, `OffboardDate`) and sign-in/MFA hygiene proves *business risk* instead of just listing accounts.
- **What I own vs. escalate:** I own the inventory, triage script, risk register, and before/after verification pack. Tenant-wide Conditional Access rollouts and break-glass architecture changes are escalated/supervised with senior admins.
