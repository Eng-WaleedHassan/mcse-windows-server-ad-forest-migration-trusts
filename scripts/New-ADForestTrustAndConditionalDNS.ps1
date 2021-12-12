<#
.SYNOPSIS
    Configures DNS Conditional Forwarders and validates Two-Way Forest Trust readiness.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$TargetForestFqdn,
    [Parameter(Mandatory)][string[]]$TargetDnsIPs
)
Import-Module ActiveDirectory, DnsServer
Write-Host "[1/3] Creating AD-Integrated DNS Conditional Forwarder for $TargetForestFqdn..." -ForegroundColor Cyan
if ($PSCmdlet.ShouldProcess($TargetForestFqdn, "Add-DnsServerConditionalForwarderZone")) {
    Add-DnsServerConditionalForwarderZone -Name $TargetForestFqdn -MasterServers $TargetDnsIPs -ReplicationScope Forest -ErrorAction SilentlyContinue
}
Write-Host "[2/3] Verifying Kerberos/LDAP SRV resolution across forest boundary..." -ForegroundColor Cyan
Resolve-DnsName -Name "_ldap._tcp.dc._msdcs.$TargetForestFqdn" -Type SRV | Format-Table Name, NameTarget, Port
Write-Host "[3/3] Auditing existing trusts & SID Filtering status..." -ForegroundColor Cyan
Get-ADTrust -Filter * | Select-Object Name, Direction, TrustType, SelectiveAuthentication, SIDFilteringForestAware | Format-Table -AutoSize
