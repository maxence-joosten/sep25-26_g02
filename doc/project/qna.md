# QNA

## Linux

### Interessante vragen

- Q: Moet er integratie gedaan worden met Active Directory vanuit alle Linux servers?
- A: Er zal een manier zijn om gebruikers te definiëren, en er zal een manier zijn om gebruikers via de domeincontroller te laten werken. "Ik denk wel dat het mogelijk is."

- Q: Alles services op apparte VMs of combineren?
- A: Niks houd je tegen om alles op 1 VM te doen. Sommige dingen werken wel beter op verschillende VMs. Het is dus niet aangeraden.

- Q: Is de TFTP server enkel bedoeld om de netwerkconfiguratie op te zetten?
- A: Ja, dit is vooral bedoeld om de netwerkconfig op te zetten.

### Extra uitleg

Alles moet geconfigureerd worden via scripting, en moet idempotent zijn (heruitvoerbaar). We gebruiken GEEN Terraform, Docker, Ansible, ...

Bvb.: je moet checken welke packages geinstalleerd zijn of niet. Dit vermijd dat het op andere systemen niet werkt.

Alles is trouwens volledig Vagrant en bash-scripts.

## JIRA

- Q: Waar moeten we onze commit message plaatsen in JIRA? Is dat in de beschrijving?
- A: Vermeld het commitnummer bij het loggen van je tijd.

- Q: Hoe specifiek moet een taak zijn wanneer we die aanmaken?
- A: Of het een hoofdtaak of subtaak is, maakt niet zoveel uit, maar wees wel specifiek (bijvoorbeeld: 4 uur werk).

- Q: In het document “Jira Assistent” staat dat er een wekelijkse upload moet gebeuren. Geldt dat ook voor ons?
- A: Nee, bij ons gebeurt dat om de drie lesweken.

- Q: Moeten we een administratiekaart maken voor het hele team?
- A: Ja, één kaart voor het hele team is voldoende. Je hoeft geen aparte zaken per periode (vier periodes) aan te maken.

- Q: Kunnen er meerdere personen als assignee worden ingesteld?
- A: Laat dit gewoon zo staan. Vul geen namen in.

- Q: Moeten we tijd loggen in het lastenboek?
- A: Noteer kort wat je hebt gedaan, maar houd het algemeen.
- A: Dit dient vooral voor inspectie en als bewijs.

- Q: Wat moeten we doen met de timeline/roadmap?
- A: Maak een tijdlijn aan in JIRA.

- Q: Moeten we dit ook koppelen aan de backlog?
- A: De roadmap en de backlog zijn twee verschillende zaken.

  ```
  In de timeline moet je werken met EPICs, daaronder gaan we taken plaatsen, daaronder subtaken.

  bv. Netwerk configureren is een goede EPIC, maar geen goede TAAK (te vaag)
  ```

- Q: Commit via JIRA?
- A: De klassen waren te vroeg aangemaakt, dus voeg gewoon het commitnummer toe in JIRA.
- A: Proper werken levert goede punten op.

- Q: Moeten we een kolom “Testen” toevoegen?
- A: Dat is pas vanaf het derde jaar.
- A: Dit jaar focussen we op correct werken; vanaf volgend jaar leggen we de puntjes op de i.
- A: Het is vooral om te leren loggen, dus niet alles in één keer doen.

- Q: Krijg je minpunten als je je eigen tijdlijn niet volgt?
- A: Nee, omdat je jezelf nog niet goed kan inschatten. Wel als je deadlines niet haalt.

- Q: Schuift de timeline doorheen het volledige semester?
- A: Ja, maar houd wijzigingen en aanpassingen goed bij.
