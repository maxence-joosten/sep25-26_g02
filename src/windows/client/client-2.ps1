# .../src/Windows/client/client-2.ps1
# Script to install RSAT Tools

# Install RSAT
Write-Host "Installing RSAT tools"
$RSATFeatures = @(
    "RSAT.ActiveDirectory.DS-LDS.Tools",
    "RSAT.DNS.Tools",
    "RSAT.FileServices.Tools",
    "RSAT.GroupPolicy.Management.Tools",
    "RSAT.ServerManager.Tools",
    "Rsat.DHCP.Tools"
)

foreach ($Feature in $RSATFeatures) {
    DISM /Online /Add-Capability /CapabilityName:$Feature~~~~0.0.1.0 | Out-Null
}

# Install Nmap
Write-Host "Installing Nmap"

$NmapInstaller = "$env:TEMP\nmap-setup.exe"

Invoke-WebRequest `
    -Uri "https://nmap.org/dist/nmap-7.98-setup.exe" `
    -OutFile $NmapInstaller

Start-Process `
    -FilePath $NmapInstaller `
    -ArgumentList "/S /winpcap_mode=yes" `
    -Wait

Write-Host "Nmap installation completed"