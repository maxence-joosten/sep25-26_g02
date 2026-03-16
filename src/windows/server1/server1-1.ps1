# .../src/Windows/server1/server1-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
$GW = "192.168.102.193"
$IP = "192.168.102.196"
$DOMAIN = "g02-syndus.internal"
$PASS = "Password@123"

# Static IP
Write-Host "Configuring IP"
New-NetIPAddress -InterfaceAlias $IFNAME -IPAddress $IP -PrefixLength 28 -DefaultGateway $GW
Set-DnsClientServerAddress -InterfaceAlias $IFNAME -ServerAddresses $IP

# Install required packages
Write-Host "Installing required features"
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# Disable Firewall
Set-NetFirewallProfile -Profile Domain, Public, Private -Enabled False

# Promote to DC
Write-Output "Promoting server1 to domain controller"
Install-ADDSForest -DomainName $DOMAIN `
    -ForestMode WinThreshold `
    -DomainMode WinThreshold `
    -InstallDns `
    -SafeModeAdministratorPassword (ConvertTo-SecureString $PASS -AsPlainText -Force) `
    -Force
