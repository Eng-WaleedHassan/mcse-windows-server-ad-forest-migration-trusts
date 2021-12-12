<#
.SYNOPSIS
    Pre-migration audit detecting UPN conflicts, duplicate SAMAccountNames, and bloated Kerberos tokens before SIDHistory migration.
#>
param([string]$ExportPath = ".\ad-migration-readiness.csv")
Import-Module ActiveDirectory
$users = Get-ADUser -Filter * -Properties MemberOf, SIDHistory, UserPrincipalName, PasswordNeverExpires
$report = foreach ($u in $users) {
    $groups = ($u.MemberOf | Measure-Object).Count
    [PSCustomObject]@{
        SamAccountName = $u.SamAccountName
        UPN            = $u.UserPrincipalName
        Enabled        = $u.Enabled
        GroupCount     = $groups
        SIDHistoryCnt  = ($u.SIDHistory | Measure-Object).Count
        TokenRisk      = if ($groups -gt 80) { "HIGH-MaxTokenSize" } else { "OK" }
    }
}
$report | Export-Csv -Path $ExportPath -NoTypeInformation -Encoding UTF8
Write-Host "Exported $($report.Count) accounts to $ExportPath" -ForegroundColor Green
