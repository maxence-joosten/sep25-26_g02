# .../src/Windows/server3/server3-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
$GW = "192.168.102.193"
$IP = "192.168.102.198"
$DOMAIN = "g02-nexus.internal"
$PASS = "Password@123"

# Static IP
Write-Output "Configuring IP"
netsh interface ip set address name=$IFNAME static $IP 255.255.255.224 $GW

# Install required packages
Write-Output "Installing required features"
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# DNS
Write-Output "Configuring DNS"
Set-DnsClientServerAddress -InterfaceAlias $IFNAME -ServerAddresses $IP

# Disable Firewall
Write-Output "Disabling Firewall"
Set-NetFirewallProfile -Profile Domain, Public, Private -Enabled False

# Promote to DC
Write-Output "Promoting server3 to domain controller"
Install-ADDSForest -DomainName $DOMAIN `
    -ForestMode WinThreshold `
    -DomainMode WinThreshold `
    -InstallDns `
    -SafeModeAdministratorPassword (ConvertTo-SecureString $PASS -AsPlainText -Force) `
    -Force
