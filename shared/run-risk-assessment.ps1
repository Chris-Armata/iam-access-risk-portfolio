<#
.SYNOPSIS
    Runs the full Identity Access Risk Assessment & Entitlement Reconciliation pipeline.
.DESCRIPTION
    Processes all 4 synthetic case datasets in the portfolio, validates findings CSVs,
    and generates an executive summary report (out/executive-summary.md).
#>
[CmdletBinding()]
param(
    [string]$BaseDir = (Split-Path $PSScriptRoot -Parent)
)

$outDir = Join-Path $BaseDir "out"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$cases = @(
    @{ Name = "Case 1 - MSP/MSSP Delegated Access";    File = "msp-case1-findings.csv" },
    @{ Name = "Case 2 - B2B SaaS Entitlement Diff";    File = "saas-case2-findings.csv" },
    @{ Name = "Case 3 - Healthtech JML Assurance";     File = "healthtech-case3-findings.csv" },
    @{ Name = "Case 4 - Fintech SoD Conflicts";        File = "fintech-case4-findings.csv" }
)

$summaryRows = @()
$totalCritical = 0; $totalHigh = 0; $totalMedium = 0

foreach ($c in $cases) {
    $path = Join-Path $outDir $c.File
    if (-not (Test-Path $path)) {
        Write-Warning "Missing findings file: $path"
        continue
    }
    $rows = Import-Csv $path
    $crit = @($rows | Where-Object { $_.Severity -eq "Critical" }).Count
    $high = @($rows | Where-Object { $_.Severity -eq "High" }).Count
    $med  = @($rows | Where-Object { $_.Severity -eq "Medium" }).Count

    $totalCritical += $crit
    $totalHigh     += $high
    $totalMedium   += $med

    $summaryRows += [PSCustomObject]@{
        Case     = $c.Name
        Total    = $rows.Count
        Critical = $crit
        High     = $high
        Medium   = $med
        Evidence = "out/$($c.File)"
    }
}

# Build Markdown Executive Summary
$reportPath = Join-Path $outDir "executive-summary.md"
$lines = @(
    "# Identity Access Risk Assessment — Executive Summary",
    "",
    "- **Generated:** $(Get-Date -Format 'yyyy-MM-dd HH:mm') UTC",
    "- **Methodology:** Raw entitlement inventory -> HR/ownership/approval reconciliation -> risk prioritization -> closure evidence",
    "- **Control Anchors:** NIST SP 800-53 (AC-2, AC-5, AC-6, IA-2) — *used as risk anchors, not a compliance attestation*",
    "- **Dataset Status:** Synthetic portfolio data (Level 1 & Level 2 evidence)",
    "",
    "## Severity Rollup Across All 4 Industries",
    "",
    "| Case Study | Total Findings | Critical | High | Medium | Evidence File |",
    "| :--- | :---: | :---: | :---: | :---: | :--- |"
)

foreach ($r in $summaryRows) {
    $lines += "| $($r.Case) | $($r.Total) | $($r.Critical) | $($r.High) | $($r.Medium) | ``$($r.Evidence)`` |"
}

$lines += ""
$lines += "**Portfolio Total:** $($totalCritical + $totalHigh + $totalMedium) findings (**$totalCritical Critical**, **$totalHigh High**, **$totalMedium Medium**)."

$lines | Set-Content -Path $reportPath -Encoding UTF8

Write-Host "`n=== Executive Summary ===" -ForegroundColor Cyan
$summaryRows | Format-Table -AutoSize
Write-Host "Saved report to: $reportPath" -ForegroundColor Green

