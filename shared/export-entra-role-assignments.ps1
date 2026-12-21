<#
.SYNOPSIS
    Read-only Microsoft Entra ID privileged role assignment inventory.
.DESCRIPTION
    Connects to Microsoft Graph using least-privilege read scopes and exports
    directory role definitions and assignments to CSV for offline risk triage.
    Run in an authorized lab/sandbox tenant; sanitize IDs before publishing.
#>
[CmdletBinding()]
param(
    [string]$OutDir = "./out"
)

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
Connect-MgGraph -Scopes "RoleManagement.Read.Directory", "Directory.Read.All"

try {
    $roleDefs = Get-MgRoleManagementDirectoryRoleDefinition
    $roleMap = @{}
    foreach ($r in $roleDefs) { $roleMap[$r.Id] = $r.DisplayName }

    $assignments = Get-MgRoleManagementDirectoryRoleAssignment -All
    $rows = foreach ($a in $assignments) {
        [PSCustomObject]@{
            AssignmentId     = $a.Id
            PrincipalId      = $a.PrincipalId
            RoleDefinitionId = $a.RoleDefinitionId
            RoleName         = $roleMap[$a.RoleDefinitionId]
            DirectoryScopeId = $a.DirectoryScopeId
            ExportedAtUtc    = (Get-Date).ToUniversalTime().ToString("o")
        }
    }

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $csvPath = Join-Path $OutDir "entra-role-assignments-$timestamp.csv"
    $rows | Export-Csv -Path $csvPath -NoTypeInformation
    Write-Output "Exported $($rows.Count) assignments to $csvPath"
}
finally {
    Disconnect-MgGraph | Out-Null
}
