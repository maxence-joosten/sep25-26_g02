# Setup Guide For Windows Environment

## Requirements
- Clone of the project's Github Repository
- .iso file for Windows Server 2022 (available via Academic Software)
- .iso file for Windows 11 (available via Academic Software)

## Checklist

## server1
- Run src/windows/server1/server1-0.ps1 to create the server1 VM
  - Before running check that the network settings in VirtualBox are appropriate for use case (Bridged for use on school hardware)
  - Fill in the folder location of the github repo, containing the rest of the required scripts (this will be used as shared folder).
  - Fill in the file location of the Windows Server 2022 .iso file.
- After the VM has been created, restart it
  - This is to make sure that Guest Additions is functional, in turn, allowing the shared folder to be mounted.
- Run Z:\src\windows\server1\server1-1.ps1
  - This script sets the static IP of the server, installs the required packages, and promotes the server to Domain Controller.
- Run Z:\src\windows\server1\server1-2.ps1
  - This script configures the various services running on the server, namely: AD users, AD OUs, shares per user, and DNS.
- server1 should now be succesfully configured.

## client
- Run src/windows/client/client-0.ps1
  - Before running check that the network settings in VirtualBox are appropriate for use case (Bridged for use on school hardware)
  - Fill in the folder location of the github repo, containing the rest of the required scripts (this will be used as shared folder).
  - Fill in the file location of the Windows 11 .iso file.
- After the VM has been created, restart it
  - This is again to make sure that Guest Additions is functional, in turn, allowing the shared folder to be mounted.
- Run Z:\src\windows\client\client-1.ps1
  - This script configures IP settings and joins server1's domain.
- Run Z:\src\windows\client\client-2.ps1
  - This script installs RSAT tools, which enables us to configure the domain and services with a GUI.
- client should now be succesfully configured.