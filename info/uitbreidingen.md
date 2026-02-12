# Uitbreidingen

In deze paragraaf worden uitbreidingen voor de basisomgeving omschreven. Hier kan je als team uit 'cherry picken': wat van deze zaken wil je implementeren? Bespreek met het team en overleg met de begeleider.

## NAT port forwarding

- Breid de NAT-configuratie (zie [basisopdracht](./basis.md)) uit met port forwarding: externe vragen op poort 80 worden afgeleverd aan de reverse proxy in DMZ. 
  Als extern IP-adres werk je niet met DHCP, maar met een statisch IP 172.22.200.**X**/16, waarbij **X** staat voor jullie groepsnummer (zie iteratie 2).
- Dit IP-adres resolved naar sepgroup**0X**.hogent.be (zonder leading zero als je groepsnummer groter is dan 9). Test door te surfen vanuit het klasnetwerk: is je website bereikbaar op https://sepgroup0X.hogent.be?

## Redundante router

- Ontdubbel je router: werk een redundante (passive) router uit die een kabelbreuk naar de switch, een kabelbreuk naar de ISP, of een falen van de eerste router, kan opvangen.
  Let wel: dit opzetten is enkel mogelijk vanaf iteratie 2!
  Als extern IP-adres werk je niet met DHCP, maar met een statisch IP (zie NAT port forwarding). De tweede router ken je 172.22.200.**10X**/16 toe, waarbij **X** staat voor jullie groepsnummer. FHRP configureer je enkel in jouw netwerk, niet aan de ISP-side.
- In een testplan test je ook de drie verschillende scenario's.
- Beide routers worden geconfigureerd vanaf de TFTP-server.

## Trunk naar bridged (TFTP) VM

- Een aparte server voor TFTP is misschien overkill: deze wordt immers enkel gebruikt om éénmalig de netwerkapparatuur in te stellen. Merge de configuratie van de TFTP-server met één van de Linux-servers die je extra opstelt - en beperk dit tot één extra VM.
- De twee services zijn weliswaar op dezelfde VM actief, maar worden op IP-adressen uit verschillende VLANs aangeboden. Scheid beide netwerken door het éne op een native interface aan te sluiten (geen VLAN tags), en het andere via een VLAN-tag toegang te geven tot de gewenste VLAN.
- Pas de switch aan zodat de VLANs toegelaten worden (native en tagged).
- Let wel: initieel wordt de TFTP-server nog steeds gebruikt om de netwerktoestellen te configureren!
- Beperk de toegang voor TFTP tot het IP-adres, gebruikt in de Management VLAN. Beperk de toegang tot de andere service tot het IP-adres, gebruikt in de VLAN 'Interne servers'.

## IPv6

- Bereid jouw netwerk voor zodat het reeds dual stack werkt: 
  - je bespreekt met je "B.4.037 ISP" jouw toegang tot het IPv6 Internet,
  - zowel IPv4 als IPv6 werken intern in het eigen netwerk.
- IPv6 routing wordt enabled voor elke VLAN (behalve Management).
- Zowel DHCP als (interne) DNS worden uitgebreid met IPv6.
- Verkeer tussen de eigen servers gaat bij voorkeur over IPv6 (werk dus de servers bij).
- De adres-range die je kan gebruiken is 2002:c1be:7e5a:<group number>00::/56.
- Bemerk: de IPv6 aansluiting werkt enkel in lokaal B.4.037, en kan dus niet gekozen worden in campus Aalst.

## CA installeren en certificaten uitrollen op Windows

- Rol een Certificate Authority (CA) uit op een Windows Server. Dit kan door de bestaande Domain Controller van het domain te gebruiken of door een afzonderlijke, nieuwe, Windows server machine toe te voegen. Je gebruikt hiervoor best de Active Directory Certificate Services feature.
- Genereer een webserver certificaat om een webserver naar keuze te laten werken met HTTPS (i.p.v. HTTP/poort 80).
- Distribueer het CA-certificaat naar client toestellen via een GPO.

## Redundante Windows server set-up

- Zorg voor een redundante Windows server set-up zodanig dat alle functionaliteit van het domain gegarandeerd blijft wanneer de DC onbeschikbaar zou worden.

## Werken met een Trust

- Maak een extra Domein Controller aan binnen een ander Active Directory-domein.
- Zorg ervoor dat een gebruiker uit het ene domein kan inloggen op een toestel in het andere domein en daar toegang heeft tot 
bepaalde bronnen. Toon aan dat er ook bronnen zijn waar deze gebruikers geen toegang tot hebben

## Uitgebreide GPO's

- Maak een extra groep aan waarbij volgende beperkingen worden opgelegd aan de gebruikers die hiervan deel uitmaken:
  * Geen toegang tot het configuratiescherm van het systeem (EN: `control panel`).
  * De achtergrond van het bureaublad is bij deze gebruikers egaal van kleur en onaanpasbaar.
  * Wijzigingen aan de taakbalk zijn niet toegestaan.
  * Uitvoerbare bestanden (`.exe`) mogen niét uitgevoerd worden in de 'Downloads' folder.
  * De default browser van het systeem (Edge) openen, toont altijd als startpagina de webserver (https://l01-thematrix.internal/).

## Nextcloud linux server

- Installeer [Nextcloud](https://nextcloud.com/). Dit is een self hosted Google Suite / OneDrive kloon. Het biedt een platform aan om bestanden te delen of te synchroniseren (= Google Drive), kalenders aan te maken en te delen (= Google Calendar), contacten bij te houden en te beheren (Google Contacts) en nog veel meer. Dankzij Nextcloud heb je de functionaliteit gelijkaardig aan Google Suite of OneDrive, maar blijf je baas over je eigen data.
- Maak naast een admin account ook minstens 1 Nextcloud-user account aan. Configureer Nextcloud daarnaast ook zodanig dat gebruikers binnen het Active Directory-domein kunnen inloggen met hun AD-credentials (en dus niét met een apart Nextcloud-account!).
- Zorg ervoor dat een Windows 10/11 client (of Linux client) de Nextcloud server kan bereiken via https://nextcloud.l01-thematrix.internal dankzij de reverse proxy.
- Installeer op de client de Nextcloud software voor clients en zorg ervoor dat je bestanden kan synchroniseren met de server en/of andere clients.
- Maak een kalender aan en zorg ervoor dat je deze kan importeren/synchroniseren met Thunderbird op een client.
- Installeer een plugin om forms te maken en deel een link naar form met iemand anders zodat die de form kan invullen.

## NetBox linux server

- Installeer [NetBox](https://netboxlabs.com/oss/netbox/). Dit is een tool die je kan gebruiken voor netwerkdocumentatie, en bevat onder andere mogelijkheden tot het documenteren van IP-adressen (IPAM), (sub)netwerken en meer. 
- NetBox maakt gebruik van een PostgreSQL databank. Integreer dit in jouw bestaande databank indien je gebruik maakt van PostgreSQL binnen jouw opstelling, of zet op deze server een lokale PostgreSQL-databank op.
- Maak binnen NetBox een overzicht van het netwerk dat je hebt opgesteld voor dit projectwerk. Zorg ervoor dat de volgende componenten van het netwerk gedocumenteerd en zichtbaar zijn:
  - Overzicht van verschillende devices (~ VM's) binnen het netwerk
  - Overzicht van de gebruikte IP-adressen, de verschillende IP-ranges alsook de VLAN's
  - Voorzie elk device met een gepaste naam en rol, en label deze bovendien ook met het correcte besturingsysteem en bijhorende versie
  - Optioneel: maak gebruik van server racks om de VM's fysiek te emuleren en verbinden met elkaar
- Zorg ervoor dat deze documentatie automatisch geprovisioned wordt bij het opzetten van jouw netwerk. 
- Zorg ervoor dat een Windows 10/11 client (of Linux client) de NetBox server kan bereiken via https://netbox.l01-thematrix.internal dankzij de reverse proxy.
- Voorzie een admin account dat kan gebruikt worden om in te loggen en de netwerkdocumentatie te raadplegen. Zorg ervoor dat er na inloggen een overzichtelijk dashboard wordt aangeboden - met behulp van dit dashboard kan de gebruiker eenvoudig navigeren naar de bovenstaande componenten.

## Reverse proxy hardening

- Wat moeilijker dan het verbergen van de versie van de reverse proxy, is het verbergen van het type / gebruikte software pakket. Zoek uit hoe nmap geen of het verkeerde type reverse proxy weergeeft.

## IoT hardware server

- Implementeer één van jouw VMs op een fysiek IoT device, zoals
  - een RaspBerry Pi
  - een device in overleg met de lectoren.
- Het IoT device kan je installeren met een default install procedure naar keuze.
- Security: het IoT device zijn data wordt beschermd d.m.v. disk encryption.
- Jouw configuratie-script logt in met ssh op dit toestel, en voert (automatisch) alle verdere configuraties uit (net zoals je zou doen met een VM).

## Database High Availability

Zet een database op met high availability als belangrijke requirement. Dat betekent concreet:

- De database is opgezet als een **cluster** met meerdere nodes (bv. Galera Cluster voor MariaDB of MySQL)
- Een **load balancer** verdeelt queries over de verschillende nodes van de cluster
- **Failover**: wanneer een van de nodes uitvalt, wordt het werk overgenomen door de andere node(s)

## Enterprise storage

In enterprise-omgevingen wordt *compute* en *storage* vaak ontdubbeld op aparte, gespecialiseerde, hardware. Experimenteer met de technologieën die daarvoor gebruikt worden.

- Zet een Linux-server op met meerdere virtuele harde schijven:
    - 2x 40GB voor het OS, samengevoegd tot 1 RAID-1 partitie;
    - 4x 128GB als opslag voor andere servers, samengevoegd tot een RAID-5 partitie met 3 actieve schijven en 1 spare.
- Zie [practice: raid](https://hogenttin.github.io/linux-training-hogent/opslinux/storage_raid/#practice-raid) in de OpsLinux Syllabus en [deze labo-opstelling](https://github.com/HoGentTIN/linux-training-labs/tree/main/raid) voor een voorbeeld.
- Pas best-practices toe bij het partitioneren van dit systeem (m.a.w. zorg dat je je keuzes in onderverdeling van partities, partitietypes, filesystemen, enz. kan verantwoorden).
- Zorg er voor dat een andere server uit jullie opstelling de storage op dit systeem kan mounten over het netwerk, hetzij via NFS, hetzij via iSCSI.
- Optioneel: pas schijfencryptie toe met LUKS
- Optioneel: kan je de performantie meten van dit storage-systeem? Heeft de keuze van bepaalde technologieën (filesysteem, netwerkprotocol, encryptie, ...) een significante invloed op de performantie?

## PXEBoot server

Zet een PXEBoot server op voor thin clients. Je kan dit volledig simuleren in VMs, maar we hebben eventueel een fysiek thin-clientsysteem ter beschikking om mee te experimenteren.

- Pas de configuratie van de DHCP-server aan zodat deze verwijst naar de PXEBoot server
- Verken de mogelijkheden van een PXEBoot-server, bv:
    - Start één of meerdere installatie-ISO('s) over het netwerk
        - Je kan ISO's van verschillende distributies ter beschikking stellen (Mint, Fedora, Pop!_OS, Zorin, ...) waarmee je Linux kan installeren op het clientsysteem
        - Je kan de installatie en configuratie automatiseren met Kickstart (dit impliceert een EL-gebaseerde distributie).
    - Start een kant-en-klare Linux client-distributie.
        - De image zullen jullie zelf moeten bouwen, maar kan een minimale grafische omgeving zijn met bv. enkel een webbrowser en teksteditor.
        - Root, /boot en /usr-partities kunnen read-only gemount worden vanaf de PXEBoot server.
        - Partities waar wijzigingen in moeten kunnen aangebracht worden (bv. /var, /home) worden gemount over een netwerkshare (bv. via de Enterprise storage server) of via een RAM-disk (nuttig voor /tmp).
        - Bij voorkeur gebeurt het beheer van gebruikers via Active Directory.
- Configureer de BIOS van een clientsysteem zodat die kan booten over het netwerk. Bij opstarten wordt het systeem doorverwezen naar de PXEBoot server die een keuzemenu presenteert met de mogelijkheden die jullie gerealiseerd hebben.
- Je kan een PXEBoot-server zo instellen dat deze op basis van het MAC-adres van het clientsysteem meteen een specifieke keuze maakt. Configureer de opstelling zodat een specifieke VM meteen het werkende Linux clientsysteem opstart.

## English

- Je werkt met je team volledig in de Engelse taal:
  - alle documentatie die je uitwerkt, is in het Engels.
  - de demo's die je geeft voor dit vak, presenteer je volledig in het Engels.
  - correct taalgebruik levert een goede score voor dit vak; incorrect Engels dan weer niet.
  - one or more of the teachers of this course are C1 certified, and hence are allowed to judge this..
