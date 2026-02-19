# QNA Linux

## Interessante vragen

Q: Moet er integratie gedaan worden met Active Directory vanuit alle Linux servers?
A: Er zal een manier zijn om gebruikers te definiëren, en er zal een manier zijn om gebruikers via de domeincontroller te laten werken. "Ik denk wel dat het mogelijk is." 

Q: Alles services op apparte VMs of combineren?
A: Niks houd je tegen om alles op 1 VM te doen. Sommige dingen werken wel beter op verschillende VMs. Het is dus niet aangeraden.

Q: Is de TFTP server enkel bedoeld om de netwerkconfiguratie op te zetten?
A: Ja, dit is vooral bedoeld om de netwerkconfig op te zetten. 

## Extra uitleg

Alles moet geconfigureerd worden via scripting, en moet idempotent zijn (heruitvoerbaar). We gebruiken GEEN Terraform, Docker, Ansible, ...

Bvb.: je moet checken welke packages geinstalleerd zijn of niet. Dit vermijd dat het op andere systemen niet werkt.

Alles is trouwens volledig Vagrant en bash-scripts.
