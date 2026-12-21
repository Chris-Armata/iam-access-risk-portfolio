# Case #4: Fintech Infrastructure — Segregation of Duties (SoD) & Entra/PIM Controls

## Executive Context
- **Organization:** PayBridge (synthetic 18-person fintech payment infrastructure provider).
- **Scope:** Financial payout controls, production change approvals, and privileged MFA/JIT hygiene.
- **Source Dataset:** `synthetic-paybridge-sod.csv`
- **Automated Triage Output:** `../out/fintech-case4-findings.csv`

## Prioritized Findings & Risk Register

| ID | User | Dept | Toxic Combination / Gap | Severity | Control Gap | Remediation & Verification Proof |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `EMP-102` | `b.osei@paybridge.example` | Finance | `Vendor_Create` + `Payment_Approve` (No phishing-resistant MFA, Standing) | **Critical** | **AC-5 / IA-2 / AC-6:** Single user can create a shell vendor and approve payouts to it with standing access and weak MFA. | Split duties immediately (retain only one role), enforce FIDO2/phishing-resistant MFA via Conditional Access, convert approval rights to PIM/JIT. **Proof:** Updated role export + CA policy + CFO sign-off. |
| `EMP-103` | `c.nwosu@paybridge.example` | Engineering | `Code_Commit` + `Prod_Deploy_Approve` (Standing) | **Critical** | **AC-5 / CM-3 / AC-6:** Developer can commit code and self-approve production deployment. | Require independent peer review/branch protection for `Prod_Deploy_Approve`; move deploy rights to time-bound JIT. **Proof:** Branch protection screenshot + role export diff. |

## Interview Defense Notes
- **Why `EMP-102` is the #1 CFO/CTO concern:** A single compromised or rogue account with both `Vendor_Create` and `Payment_Approve` enables end-to-end disbursement fraud without collusion.
- **Compensating control if split isn't immediately possible (small team reality):** In an 18-person fintech, if headcount blocks a full split temporarily, document a time-bound exception (`ExceptionTicket`), enforce **phishing-resistant MFA**, require **PIM/JIT activation**, and add independent **daily reconciliation alerts** by Finance/Compliance.
