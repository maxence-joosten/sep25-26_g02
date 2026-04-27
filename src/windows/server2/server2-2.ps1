Install-ADDSDomainController `
    -DomainName "g02-syndus.internal" `
    -InstallDns `
    -Credential (Get-Credential) `
    -ReplicationSourceDC "server1.g02-syndus.internal" `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "Password@123" -AsPlainText -Force) `
    -Force