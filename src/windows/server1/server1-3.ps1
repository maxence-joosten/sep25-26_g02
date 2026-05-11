# .../src/Windows/server1/server1-3.ps1
# Config Domain Trust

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
