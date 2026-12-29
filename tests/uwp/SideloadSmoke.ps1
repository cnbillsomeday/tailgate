[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $PackagePath,
    [Parameter(Mandatory = $true)][string] $CertificatePath
)

$ErrorActionPreference = 'Stop'
$PSModulePath = $env:PSModulePath
Import-Module Appx -UseWindowsPowerShell -ErrorAction SilentlyContinue | Out-Null
Write-Output "Installing certificate to TrustedPeople..."
try {
    Import-Certificate -FilePath $CertificatePath -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' -ErrorAction Stop | Out-Null
    Write-Output "Imported to LocalMachine\TrustedPeople"
} catch {
    Write-Output "LocalMachine import failed: $($_.Exception.Message)"
}
Import-Certificate -FilePath $CertificatePath -CertStoreLocation 'Cert:\CurrentUser\TrustedPeople' -ErrorAction Stop | Out-Null
Write-Output "Imported to CurrentUser\TrustedPeople"

Write-Output "Adding AppxPackage from $PackagePath ..."
try {
    Add-AppxPackage -Path $PackagePath -ForceApplicationShutdown -ErrorAction Stop
} catch {
    Write-Output ("INSTALL FAILED: " + ($_ | Format-List * -Force | Out-String))
    throw
}
$found = Get-AppxPackage -Name Tailgate -ErrorAction Stop
if (-not $found) { throw "Package Tailgate not found after installation" }
$fullName = ($found | Select-Object -First 1).PackageFullName
Write-Output "Installed package: $fullName"
Remove-AppxPackage -Package $fullName -ErrorAction Stop
Write-Output "Removed package cleanly"
