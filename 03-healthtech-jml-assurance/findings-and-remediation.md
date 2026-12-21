# Case #3: Healthcare Tech Joiner-Mover-Leaver (JML) & PHI Access Assurance

## Executive Context
- **Organization:** PulseHealth (synthetic 24-person healthcare technology company).
- **Scope:** Clinical EHR, Patient Portal, and Claims Export access mapped against HR JML events and quarterly certification status.
- **Source Dataset:** `synthetic-healthtech-jml.csv`
- **Automated Triage Output:** `../out/healthtech-case3-findings.csv`

## Prioritized Findings & Risk Register

| ID | User | Event / Dept | Role (PHI) | Severity | Control Gap | Remediation & Verification Proof |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `H-3002` | `c.okafor@pulsehealth.example` | Leaver / Support | `Patient_Portal_Admin` (Yes) | **Critical** | **AC-2 / HIPAA:** Terminated `2026-11-05` yet retains PHI admin access; certification `Overdue`. | Disable account, revoke `Patient_Portal_Admin`, audit access logs since Nov 5. **Proof:** Deprovisioning ticket + log extract. |
| `H-3006` | `t.williams@pulsehealth.example` | Leaver / ClinicalOps | `Clinical_EHR_Read` (Yes) | **Critical** | **AC-2 / HIPAA:** Terminated `2026-12-02` yet retains EHR read access; certification `Overdue`. | Revoke EHR role and verify SSO session termination. **Proof:** Updated entitlement export. |
| `H-3001` | `n.adeola@pulsehealth.example` | Mover / Billing | `Clinical_EHR_Write` (Yes) | **High** | **AC-6:** Transferred to Billing (`2026-10-15`) but kept `Clinical_EHR_Write`; certification `Overdue`. | Strip legacy EHR write access; reassign to minimum-necessary Billing role. **Proof:** Manager sign-off + role diff. |
| `H-3004` | `p.suleiman@pulsehealth.example` | Mover / Engineering | `Claims_Export_Bulk` (Yes) | **High** | **AC-6:** Moved to Engineering (`2026-09-20`) while holding bulk PHI export rights; certification `Pending`. | Remove bulk PHI export from standard engineering account; use de-identified test data. **Proof:** Updated role matrix. |

## Interview Defense Notes
- **Why Movers are a blind spot:** Most small teams catch *Leavers* eventually, but **Movers** silently accumulate permissions across departments—creating unnecessary PHI exposure that fails "minimum necessary" audits.
- **What proves audit readiness:** Auditors look for a closed loop: HR event date -> role removal timestamp -> assigned reviewer sign-off (`Reviewer` cannot be `NONE`).
