<#
.SYNOPSIS
    Joins a real Microsoft Graph Entra role export with an HR/lifecycle CSV.
.DESCRIPTION
    Bridges shared/export-entra-role-assignments.ps1 output with HR status,
    offboard dates, and owner metadata so the same triage rules run on real tenants.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$EntraExportCsv,
    [Parameter(Mandatory=$true)][string]$HrRosterCsv,
    [string]$OutCsv = "./out/reconciled-entra-risks.csv"
)

if (-not (Test-Path $EntraExportCsv)) { throw "Entra export not found: $EntraExportCsv" }
if (-not (Test-Path $HrRosterCsv))    { throw "HR roster not found: $HrRosterCsv" }

$entra = Import-Csv $EntraExportCsv
$hrMap = @{}
foreach ($h in (Import-Csv $HrRosterCsv)) {
    $hrMap[$h.PrincipalId] = $h
}

$findings = foreach ($row in $entra) {
    $hr = $hrMap[$row.PrincipalId]
    $reasons = @()
    $severity = "Low"

    if (-not $hr) {
        $reasons += "AC-2: Orphaned/unmatched privileged assignment (not in HR roster)"
        $severity = "Critical"
    }
    elseif ($hr.EmploymentStatus -eq "Offboarded" -or $hr.EmploymentStatus -eq "Terminated") {
        $reasons += "AC-2: Offboarded identity retains privileged role"
        $severity = "Critical"
    }

    if ($row.RoleName -match "Global Administrator|Privileged Role Administrator") {
        $reasons += "AC-6: High-privilege directory role (verify PIM/JIT eligibility & MFA)"
        if ($severity -eq "Low") { $severity = "High" }
    }

    if ($reasons.Count -gt 0) {
        [PSCustomObject]@{
            PrincipalId = $row.PrincipalId
            RoleName    = $row.RoleName
            HRStatus    = if ($hr) { $hr.EmploymentStatus } else { "UNMATCHED" }
            Severity    = $severity
            Findings    = ($reasons -join " | ")
        }
    }
}

$findings | Export-Csv -Path $OutCsv -NoTypeInformation
Write-Host "Reconciled $($entra.Count) role assignments -> $($findings.Count) findings saved to $OutCsv" -ForegroundColor Green
