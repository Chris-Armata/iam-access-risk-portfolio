# Technical Assurance Standards & Evidence Methodology

This document defines the risk-rating criteria, remediation boundaries, and Microsoft Graph permission governance used across the `iam-access-risk-portfolio` case studies and PowerShell toolkit.

---

## 1. Severity & Risk-Rating Methodology

Findings are not rated Critical by default simply because an account holds an administrative role or toxic combination. Each finding is evaluated using **Business Impact × Exploitability/Likelihood**, adjusted for **Existing Mitigating Controls**.

### Required Evidence Fields Per Finding
Every finding in the evidence registers (`out/*-findings.csv`) is designed to answer:
1. **Affected Identity / Entitlement** (synthetic identifier in portfolio labs)
2. **Supporting Evidence** (exact export source, script output, or reconciliation mismatch)
3. **Business Impact** (blast radius if abused—tenant-wide, multi-tenant, financial, or single-app)
4. **Exploitability / Likelihood** (e.g., active leaver account, standing permanent role, no MFA/PIM)
5. **Existing Mitigating Controls** (e.g., Conditional Access, PIM approval, break-glass monitoring, or *None documented*)
6. **Severity Rationale** (why the combination of impact, likelihood, and controls earned the rating)
7. **Recommended Corrective Action** (specific, verifiable remediation step)

### Severity Definitions
| Severity | Criteria | Example Context |
| :--- | :--- | :--- |
| **Critical** | High business impact + high exploitability + weak/missing mitigating controls. Enables direct tenant compromise, unauthorized multi-tenant access, or unmitigated financial/data abuse. | Active Global Admin or delegated partner admin linked to a terminated employee; unmitigated toxic SoD conflict with no approval control. |
| **High** | High impact with partial mitigating controls, or elevated standing privileges without documented ownership/justification. | Permanent privileged role where PIM eligible assignment is expected, or broad delegated role with active MFA but no periodic review. |
| **Medium** | Moderate blast radius or governance/documentation gap that increases risk over time without immediate direct exploitability. | Stale non-privileged group membership, missing role-owner metadata, or overdue access review record. |
| **Low** | Minor hygiene improvement or policy alignment item with minimal standalone risk. | Naming convention drift or non-sensitive attribute inconsistency. |

---

## 2. Remediation & Assurance Boundaries

To prevent any ambiguity between assessment findings and production changes, this portfolio strictly separates four distinct stages:

1. **Assessment Performed:** Read-only data collection, reconciliation, and risk analysis completed against exported data or scoped read-only access.
2. **Remediation Proposed:** Corrective actions documented in the findings register and management report for client/owner review.
3. **Remediation Implemented in a Lab:** Proposed changes tested and validated inside a synthetic or isolated lab environment (not a client production tenant).
4. **Remediation Independently Verified:** Post-change evidence re-collected and validated after authorised owners execute changes in production. Only Stage 4 is marked **Closed** in live engagements.

---

## 3. Microsoft Graph Permissions & Least-Privilege Governance

Read-only permissions are **not** automatically low-risk—broad directory read scopes expose sensitive tenant metadata, user attributes, and role structures. In live engagements, permissions are scoped to the narrowest requirement and require explicit written authorisation.

| Graph Permission | Data Retrieved | Why It Is Needed | Permission Type | Admin Consent Required | Narrower Scope / Removal Option |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `RoleManagement.Read.Directory` | Entra directory role definitions, permanent assignments, and eligible PIM assignments (where licensed). | Core requirement for privileged access inventory and standing vs. eligible analysis. | Delegated (preferred for interactive exports) or Application | Yes (Global Admin / Privileged Role Admin) | Required for privileged role reviews; cannot be removed for Offer A. |
| `Directory.Read.All` | Broad read access to users, groups, group memberships, service principals, and directory objects. | Resolves group-based role assignments, account status (`accountEnabled`), and ownership mapping. | Delegated (preferred) or Application | Yes | **Can be replaced** with narrower scopes (`User.Read.All` + `GroupMember.Read.All`) when full directory metadata or application objects are out of scope. |
| `DelegatedAdminRelationship.Read.All` *(GDAP extension)* | Microsoft CSP GDAP relationships, delegated roles, and partner security group mappings. | Required only for MSP/MSSP delegated customer-tenant access reviews (Offer B). | Delegated | Yes (Partner Center / Entra) | **Omit completely** for internal single-tenant assessments (Offer A) or non-CSP providers. |

### Operational Guardrails
* **Offline Export Option:** For initial pilots or sensitive tenants, clients may run the read-only export script internally and supply sanitized CSV/JSON outputs—eliminating external tenant access altogether.
* **Licensing Boundary:** PIM eligible-assignment and activation-control checks require **Microsoft Entra ID P2** or **Microsoft Entra ID Governance** licensing. Tenants without P2/Governance are assessed strictly on active directory role assignments.
