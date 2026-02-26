# .../src/Windows/client/client-1.ps1
# Script to configure IP, install RSAT tools, and join domain

# Variables
$IFNAME = "Ethernet"
$DOMAIN = "g02-syndus.internal"
$PASS = "Password@123"
$SECUREPASS = ConvertTo-SecureString $PASS -AsPlainText -Force
$CREDENTIAL = New-Object System.Management.Automation.PSCredential("$USER@$DOMAIN", $SECUREPASS)

# IP via DHCP
Write-Host "Configuring IP"
netsh interface ip set address name=$IFNAME source=dhcp
netsh interface ip set dns name=$IFNAME source=dhcp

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

# Join domain
Write-Host "Joining domain"
Add-Computer -DomainName $DOMAIN -Credential $CREDENTIAL -Force -Restart