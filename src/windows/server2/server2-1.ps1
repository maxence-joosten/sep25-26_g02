# .../src/Windows/server2/server2-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
$DOMAIN = "g02-syndus.internal"
$GW = "192.168.102.193"
$IP = "192.168.102.197"
$IP2 = "192.168.102.196"
$GW_IPV6 = "2001:470:5269:0221::1"
$IPV6 = "2001:470:5269:0221::197"
$IPV6_2 = "2001:470:5269:0221::196"
$DNS = @( $IP2, $IP, $IPV6_2, $IPV6 )


# Static IP
Write-Host "Configuring IP"
netsh interface ip set address name=$IFNAME static $IP 255.255.255.224 $GW
netsh interface ip set dns name=$IFNAME static $IP2
netsh interface ip add dns name=$IFNAME $IP index=2

Write-Host "Configuring IPv6"
New-NetIPAddress -InterfaceAlias $IFNAME -AddressFamily IPv6 -IPAddress $IPV6 -PrefixLength 64 -DefaultGateway $GW_IPV6 -ErrorAction SilentlyContinue | Out-Null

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
    # -SafeModeAdministratorPassword (ConvertTo-SecureString "Password@123" -AsPlainText -Force) `
    -Force