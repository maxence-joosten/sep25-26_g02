# .../src/Windows/server1/server1-2.ps1
# Config DNS, AD

# Variables
$REVERSE = "102.168.192.in-addr.arpa"
$RANGE = "192.168.102.129"
$DOMAIN = "g02-syndus.internal"

$pathOUs = "Z:\src\windows\server1\ous.csv"
$pathUsers = "Z:\src\windows\server1\users.csv"

# DNS
Write-Output "Creating Forward lookup zone"
Add-DnsServerPrimaryZone -Name $DOMAIN -ZoneFile "$DOMAIN.DNS" -DynamicUpdate None

Write-Ouput "Creating Reverse lookup zone"
Add-DnsServerPrimaryZone -NetworkId $RANGE/25 -ZoneFile "$REVERSE.DNS" -DynamicUpdate None

Write-Output "Creating A records"
Add-DnsServerResourceRecordA -Name "server1" -ZoneName $DOMAIN -IPv4Address "192.168.102.196"
Add-DnsServerResourceRecordA -Name "db" -ZoneName $DOMAIN -IPv4Address "192.168.102.195"
Add-DnsServerResourceRecordA -Name "web" -ZoneName $DOMAIN -IPv4Address "192.168.102.194"

Write-Output "Creating ptr records"
Add-DnsServerResourceRecordPtr -Name ("192.168.102.196".Split('.')[-1]) -ZoneName $REVERSE -PtrDomainName "server1.$NAME"
Add-DnsServerResourceRecordPtr -Name ("192.168.102.195".Split('.')[-1]) -ZoneName $REVERSE -PtrDomainName "db.$NAME"
Add-DnsServerResourceRecordPtr -Name ("192.168.102.194".Split('.')[-1]) -ZoneName $REVERSE -PtrDomainName "web.$NAME"

Write-Ouput "Creating CNAME records"
Add-DnsServerResourceRecordCName -Name "www" -ZoneName $DOMAIN  -HostNameAlias "web.$DOMAIN" -ErrorAction SilentlyContinue

# AD
Write-Ouput "Creating OUs"
Import-Module ActiveDirectory
Import-Csv -Path $pathOUs -Delimiter ";" | ForEach-Object {

    $path = $_.Path
    $nameOU = $_.Naam

    New-ADOrganizationalUnit -Name $nameOU -Path $path
}

Write-Output "Creating Users"
Import-Csv -Path $pathUsers -Delimiter ";" | ForEach-Object {

    $userName = $_.Username
    $dep = $_.Department
    $fName = $_.FirstName
    $lName = $_.LastName
    $pass = $(ConvertTo-SecureString $_.Password -AsPlainText -Force)
    $domain = "g02-syndus.internal"
    $Name = $fName + "_" + $lName

    if (-NOT(Get-ADUser  -Filter { Name -eq $Name })) {
        Switch ($dep) {
            "Admins" {
                New-ADUser -Name $Name -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Domain-Admins,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False
                Add-ADGroupMember "Domain Admins" $userName
            }
            "Management" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Management,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Development" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Development,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "HR" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=HR,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Sales" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Sales,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Public-Relations" { New-ADUser -Name $Name  -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=PublicRelations,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
            "Extern" { New-ADUser -Name $Name -SamAccountName $userName -GivenName $fName -Surname $lName -UserPrincipalName "$($userName)@$($domain)" -Path "OU=Extern,OU=Domain-Users,DC=g02-syndus,DC=internal"-AccountPassword $pass -Enabled $true -department $dep -ChangePasswordAtLogon $False }
        }    
    }
        
    makeDirectory $dep $userName
}
