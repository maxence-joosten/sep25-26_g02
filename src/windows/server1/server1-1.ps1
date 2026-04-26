# .../src/Windows/server1/server1-1.ps1
# Script to configure IP and install server features

# Variables
$IFNAME = "Ethernet"
$GW = "192.168.102.193"
$IP = "192.168.102.196"
$IP2 = "192.168.102.197"
$GW_IPV6 = "2001:470:5269:0221::1"
$IPV6 = "2001:470:5269:0221::196"
$IPV6_2 = "2001:470:5269:0221::197"
$DOMAIN = "g02-syndus.internal"
$PASS = "Password@123"

# Static IP
Write-Host "Configuring IP"
netsh interface ip set address name=$IFNAME static $IP 255.255.255.224 $GW
netsh interface ip set dns name=$IFNAME static $IP
netsh interface ip add dns name=$IFNAME $IP2 index=2

Write-Host "Configuring IPv6"
New-NetIPAddress -InterfaceAlias $IFNAME -AddressFamily IPv6 -IPAddress $IPV6 -PrefixLength 64 -DefaultGateway $GW_IPV6 -ErrorAction SilentlyContinue | Out-Null
Set-DnsClientServerAddress -InterfaceAlias $IFNAME -ServerAddresses @($IP, $IP2, $IPV6, $IPV6_2)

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
