# .../src/Windows/server2/server2-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
$DOMAIN = "g02-syndus.internal"
$GW = "192.168.102.193"
$IP = "192.168.102.198"
$IP2 = "192.168.102.196"
$DNS = @("192.168.102.196", "192.168.102.198")


# Static IP
Write-Host "Configuring IP"
netsh interface ip set address name=$IFNAME static $IP 255.255.255.254 $GW
netsh interface ip set dns name=$IFNAME static $IP
netsh interface ip add dns name=$IFNAME $IP2 index=2

# DNS
Set-DnsClientServerAddress -InterfaceAlias $IFNAME -ServerAddresses $DNS

# Install required packages
Write-Host "Installing required features"
Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools

# Disable Firewall
Set-NetFirewallProfile -Profile Domain, Public, Private -Enabled False

# Join domain
Import-Module ADDSDeployment

Install-ADDSDomainController `
    -DomainName $DOMAIN `
    -InstallDns `
    -Credential (Get-Credential) `
    -ReplicationSourceDC "server1.$DOMAIN" `
    -DatabasePath "C:\Windows\NTDS" `
    -LogPath "C:\Windows\NTDS" `
    -SysvolPath "C:\Windows\SYSVOL" `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "Password@123" -AsPlainText -Force) `
    -Force