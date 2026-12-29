[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string] $PackagePath,
    [Parameter(Mandatory = $true)][string] $CertificatePath
)

$ErrorActionPreference = 'Stop'
Write-Output "Installing certificate to TrustedPeople..."
try {
    Import-Certificate -FilePath $CertificatePath -CertStoreLocation 'Cert:\LocalMachine\TrustedPeople' | Out-Null
} catch {
    Write-Output "LocalMachine import failed ($($_.Exception.Message)); trying CurrentUser"
    Import-Certificate -FilePath $CertificatePath -CertStoreLocation 'Cert:\CurrentUser\TrustedPeople' | Out-Null
}
Import-Certificate -FilePath $CertificatePath -CertStoreLocation 'Cert:\CurrentUser\TrustedPeople' | Out-Null

Write-Output "Adding AppxPackage from $PackagePath ..."
$pkg = Add-AppxPackage -Path $PackagePath -PassThru -ErrorAction Stop
Write-Output "Installed package: $($pkg.PackageFullName)"
$found = Get-AppxPackage -PackageFullName $pkg.PackageFullName -ErrorAction Stop
if (-not $found) { throw "Package not found after installation" }
Remove-AppxPackage -Package $pkg.PackageFullName -ErrorAction Stop
Write-Output "Removed package cleanly"
