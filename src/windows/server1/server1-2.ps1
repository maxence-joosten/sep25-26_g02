# .../src/Windows/server1/server1-2.ps1
# Config DNS, AD

# Variables
$GW = "192.168.102.193"
$IP = "192.168.102.196"
$REVERSE = "102.168.192.in-addr.arpa"
$DOMAIN = "g02-syndus.internal"

# DNS

# AD
Write-Ouput "Creating OUs"
Import-Module ActiveDirectory
$pathOUs = "Z:\src\windows\server1\ous.csv"
Import-Csv -Path $pathOUs -Delimiter ";" | ForEach-Object {

    $path = $_.Path
    $nameOU = $_.Naam

    New-ADOrganizationalUnit -Name $nameOU -Path $path
}

Write-Output "Creating Users"
$pathUsers = "Z:\src\windows\server1\users.csv"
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
