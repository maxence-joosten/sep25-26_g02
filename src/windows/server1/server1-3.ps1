# .../src/Windows/server1/server1-3.ps1
# Config Domain Trust

New-ADTrust `
    -Name "g02-syndus.internal" `
    -SourceForest "g02-syndus.internal" `
    -TargetForest "g02-nexus.internal" `
    -TrustType External `
    -Direction Bidirectional `
    -Authentication OneWay:Outbound `
    -Credential (Get-Credential)