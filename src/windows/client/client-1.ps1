# .../src/Windows/client/client-1.ps1
# Script to configure IP, and join domain

# Set-ExecutionPolicy Unrestricted -force

# Variables
$IFNAME = "Ethernet"
$DOMAIN = "g02-syndus.internal"
$USER = "Administrator"
$PASS = "Password@123"
$SECUREPASS = ConvertTo-SecureString $PASS -AsPlainText -Force
$CREDENTIAL = New-Object System.Management.Automation.PSCredential("$USER@$DOMAIN", $SECUREPASS)

# IP via DHCP
Write-Host "Configuring IP"
netsh interface ip set address name=$IFNAME source=dhcp
netsh interface ip set dns name=$IFNAME source=dhcp

# Join domain
Write-Host "Joining domain"
Add-Computer -DomainName $DOMAIN -Credential $CREDENTIAL -Force -Restart