# .../src/Windows/server2/server2-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
# $DOMAIN = "g02-syndus.internal"
$GW = "192.168.102.193"
$IP = "192.168.102.197"
$IP2 = "192.168.102.196"
$DNSForwarders = @("1.1.1.1", "1.0.0.1")

# Static IP
Write-Output "Configuring IP"
netsh interface ip set address name=$IFNAME static $IP 255.255.255.224 $GW

# Install required packages
Write-Output "Installing required features"
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# DNS
Write-Output "Configuring DNS"
Set-DnsClientServerAddress -InterfaceAlias $IFNAME -ServerAddresses ($IP2, "127.0.0.1")
Set-DnsServerForwarder -IPAddress $DNSForwarders

# Disable Firewall
Set-NetFirewallProfile -Profile Domain, Public, Private -Enabled False

# Promote to DC and Replicate from server1
Write-Output "Promoting and Replicating"
Import-Module ADDSDeployment

Install-ADDSDomainController `
    -DomainName "g02-syndus.internal" `
    -InstallDns `
    -Credential (Get-Credential) `
    -ReplicationSourceDC "server1.g02-syndus.internal" `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "Password@123" -AsPlainText -Force) `
    -Force

