# .../src/Windows/server1/server1-2.ps1
# Config DNS, AD

# Variables
$REVERSE = "102.168.192.in-addr.arpa"
$RANGE = "192.168.102.128"
$DOMAIN = "g02-syndus.internal"
$NEXUS_MASTER_V4 = "192.168.102.198"
$NEXUS_MASTER_V6 = "2001:470:5269:0221::198"

$pathOUs = "Z:\src\windows\server1\ous.csv"
$pathUsers = "Z:\src\windows\server1\users.csv"
$NEXTCLOUD_BIND_USERNAME = "nextcloud-bind"
$NEXTCLOUD_BIND_PASSWORD = "NextcloudBind@123"

# DNS
Write-Output "Creating Forward lookup zone"
Add-DnsServerPrimaryZone -Name $DOMAIN -ZoneFile "$DOMAIN.DNS" -DynamicUpdate None

Add-DnsServerConditionalForwarderZone -Name "g02-nexus.internal" -MasterServers @($NEXUS_MASTER_V4, $NEXUS_MASTER_V6)

Write-Output "Creating Reverse lookup zone"
Add-DnsServerPrimaryZone -NetworkId $RANGE/25 -ZoneFile "$REVERSE.DNS" -DynamicUpdate None

Write-Output "Creating A records"
Add-DnsServerResourceRecordA -Name "server1" -ZoneName $DOMAIN -IPv4Address "192.168.102.196"
Add-DnsServerResourceRecordA -Name "db" -ZoneName $DOMAIN -IPv4Address "192.168.102.199"
Add-DnsServerResourceRecordA -Name "web" -ZoneName $DOMAIN -IPv4Address "192.168.102.203"

Write-Output "Creating AAAA records"
Add-DnsServerResourceRecordAAAA -Name "server1" -ZoneName $DOMAIN -IPv6Address "2001:470:5269:0221::196"
Add-DnsServerResourceRecordAAAA -Name "db" -ZoneName $DOMAIN -IPv6Address "2001:470:5269:0221::199"
Add-DnsServerResourceRecordAAAA -Name "web" -ZoneName $DOMAIN -IPv6Address "2001:470:5269:0221::203"

Write-Output "Creating ptr records"
Add-DnsServerResourceRecordPtr -Name "196" -ZoneName $REVERSE -PtrDomainName "server1.$DOMAIN"
Add-DnsServerResourceRecordPtr -Name "199" -ZoneName $REVERSE -PtrDomainName "db.$DOMAIN"
Add-DnsServerResourceRecordPtr -Name "203" -ZoneName $REVERSE -PtrDomainName "web.$DOMAIN"

Write-Output "Creating CNAME records"
Add-DnsServerResourceRecordCName -Name "www" -ZoneName $DOMAIN  -HostNameAlias "web.$DOMAIN" -ErrorAction SilentlyContinue

# AD
Write-Output "Creating OUs"
Import-Module ActiveDirectory
Import-Csv -Path $pathOUs -Delimiter ";" | ForEach-Object {

    $path = $_.Path
    $nameOU = $_.Name

    New-ADOrganizationalUnit -Name $nameOU -Path $path
}

if (-not (Get-ADUser -Filter "SamAccountName -eq '$NEXTCLOUD_BIND_USERNAME'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name "Nextcloud Bind" `
        -SamAccountName $NEXTCLOUD_BIND_USERNAME `
        -UserPrincipalName "$NEXTCLOUD_BIND_USERNAME@$DOMAIN" `
        -Path "OU=Domain-Users,DC=g02-syndus,DC=internal" `
        -AccountPassword (ConvertTo-SecureString $NEXTCLOUD_BIND_PASSWORD -AsPlainText -Force) `
        -Enabled $true `
        -ChangePasswordAtLogon $False `
        -PasswordNeverExpires $true `
        -Description "Read-only bind account for Nextcloud LDAP"
}

# Shared folder creation loop

$base = "C:\ActiveDirectory\shares\users"

if (-not (Test-Path $base)) {
    New-Item -ItemType Directory -Path $base
}

if (-not (Get-SmbShare -Name "users$" -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name "users$" -Path $base -FullAccess "Domain Admins"
}

function makeDirectory($name) {

    $basePath = "C:\ActiveDirectory\shares\users"
    $userPath = "$basePath\$name"

    if (-not (Test-Path $userPath)) {

        New-Item -Path $userPath -ItemType Directory

        $acl = Get-Acl $userPath

        $userRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            $name,
            "Modify",
            "ContainerInherit,ObjectInherit",
            "None",
            "Allow"
        )

        $adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            "Domain Admins",
            "FullControl",
            "ContainerInherit,ObjectInherit",
            "None",
            "Allow"
        )

        $acl.SetAccessRuleProtection($true, $false)
        $acl.SetAccessRule($userRule)
        $acl.AddAccessRule($adminRule)

        Set-Acl $userPath $acl
    }

    Set-ADUser $name `
        -HomeDrive "H:" `
        -HomeDirectory "\\g02-syndus.internal\users$\$name"
}

Write-Output "Creating Users + Shares"
Import-Csv -Path $pathUsers -Delimiter ";" | ForEach-Object {

    $userName = $_.Username
    $dep = $_.Department
    $fName = $_.FirstName
    $lName = $_.LastName
    $pass = $(ConvertTo-SecureString $_.Password -AsPlainText -Force)
    $domain = "g02-syndus.internal"
    $Name = $fName + "_" + $lName

    if (-NOT(Get-ADUser  -Filter { Name -eq $userName })) {
        Switch ($dep) {
            "Admins" {
                New-ADUser -Name $Name -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Domain-Admins,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False
                Add-ADGroupMember "Domain Admins" $userName
            }
            "Management" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Management,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Development" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Development,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "HR" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=HR,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Sales" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Sales,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "PR" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=PublicRelations,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Extern" { New-ADUser -Name $Name -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Extern,OU=Domain-Users,DC=g02-syndus,DC=internal" -AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
        }    
    }
     
    makeDirectory $userName
}