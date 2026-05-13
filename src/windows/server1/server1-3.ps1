# .../src/Windows/server1/server1-3.ps1
# Config Domain Trust

# Domain Trust
Write-Host "Configuring Domain Trust"
$scriptBlock = {
    $localforest = [System.DirectoryServices.ActiveDirectory.Forest]::getCurrentForest() 
    $strRemoteForest = 'g02-nexus.internal'
    $strRemoteUser = 'g02-nexus.internal\administrator' ## This is an enterprise admin on the remote side
    $strRemotePassword = 'Password@123' 
    $remoteContext = New-Object System.DirectoryServices.ActiveDirectory.DirectoryContext('Forest', $strRemoteForest, $strRemoteUser, $strRemotePassword) 
    $remoteForest = [System.DirectoryServices.ActiveDirectory.Forest]::getForest($remoteContext) 
    $localForest.CreateTrustRelationship($remoteForest, 'Bidirectional') 
}
Invoke-Command -ScriptBlock $scriptBlock

# Cross Forest Share
Write-Output "Create share directory"
New-Item -Path "C:\NexusShare" -ItemType Directory

Write-Host "Create SMB share"
New-SmbShare -Name "nexusshare" -Path "C:\NexusShare"

Write-Host "Granting access to g02-nexus\Confucius"
$acl = Get-Acl "C:\NexusShare"
$rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    "g02-nexus\Confucius",
    "Modify",
    "ContainerInherit,ObjectInherit",
    "None",
    "Allow"
)
$acl.AddAccessRule($rule)
Set-Acl "C:\NexusShare" $acl
Grant-SmbShareAccess `
    -Name "crossshare" `
    -AccountName "g02-nexus\Confucius" `
    -AccessRight Change `
    -Force