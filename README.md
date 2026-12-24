# Identity Access Risk Analysis Portfolio

An evidence-driven portfolio demonstrating **Identity Access Risk Analysis** (inventory, entitlement review, risk prioritization, remediation, and audit evidence) for **11–25 employee organizations** across four industries.

## Positioning & Methodology
- **Focus:** Identity Access Risk Analysis (Assessment, Entitlement Analysis, Evidence Collection, Supervised Remediation).
- **Workflow:** `Inventory -> Entitlement & Conflict Analysis -> Risk Prioritization -> Remediation & Audit Proof`
- **Control Anchors:** NIST SP 800-53 **AC-2** (Account Management), **AC-5** (Separation of Duties), **AC-6** (Least Privilege), **IA-2** (Identification and Authentication).
- **Lab Disclaimer:** Datasets in this repository are **synthetic** for portfolio demonstration. Scripts are designed to ingest real Microsoft Entra ID exports via Microsoft Graph PowerShell (`RoleManagement.Read.Directory`, `Directory.Read.All`) in authorized lab/sandbox tenants.

## Portfolio Structure
| Folder | Industry Profile | Core Risk Demonstrated | Primary Tools |
| :--- | :--- | :--- | :--- |
| `01-msp-mssp-delegated-access/` | **MSP / MSSP** | Delegated admin sprawl, offboarded contractor access, MFA gaps | Entra ID, Graph PowerShell, CSV/Excel, `draw.io` |
| `02-b2b-saas-entitlement-diff/` | **Cloud-Native B2B SaaS** | Internal vs. support role matrix, stale API/service access | IAM role CSV, Excel/SQL diff |
| `03-healthtech-jml-assurance/` | **Healthcare Tech** | Joiner-mover-leaver drift, clinical/portal RBAC certification | Role-permission matrix, NIST/ISO mapping |
| `04-fintech-paybridge-sod/` | **Fintech Infrastructure** | SoD conflicts (`Vendor_Create` vs. `Payment_Approve`), Entra CA/PIM | SoD matrix, JIT/CA control design |

## Technical Assurance Standards
- **Severity Methodology, Remediation Boundaries & Microsoft Graph Permissions:** See [docs/TECHNICAL-ASSURANCE-STANDARDS.md](docs/TECHNICAL-ASSURANCE-STANDARDS.md).

