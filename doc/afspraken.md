# Algemene afspraken

1. Samenwerking
   - We werken elke week minstens 1 uur extra samen voor de voorbereiding van opvolgingsgesprekken.
   - Aanwezigheid tijdens afgesproken meetings is verplicht. Indien je niet kan, verwittig je minstens 24 uur op voorhand.
   - Iedereen neemt actief deel aan discussies en beslissingen.

2. Planning & Organisatie
   - Het Kanban-bord wordt regelmatig geüpdatet.
   - Tijdregistratie wordt correct en tijdig ingevuld.
   - Elke zondag om 23u59 moet zowel het Kanban-bord als de tijdregistratie volledig up-to-date zijn.
   - Taken worden eerlijk verdeeld volgens workload en vaardigheden.

3. Communicatie
   - Alle communicatie verloopt via Discord.
   - Belangrijke beslissingen worden altijd bevestigd in het daarvoor voorziene kanaal.
   - Documentatie wordt in het Engels geschreven, net als commentaar in code en scriptjes.

4. Code & Bestandenbeheer
   - Communiceer op voorhand welke bestanden je wilt aanpassen om merge conflicts te vermijden.
   - Bestandsnamen/directory-namen niet meet hoofdletter starten. Enkel all-caps bv. `README.md`.
   - `git pull --rebase` voordat je bestanden begint aan te passen.
   - Push regelmatig je werk naar de repository.
   - Test je code vóór je deze pusht naar de main branch.

   - Work with clear commit messages
     - when adding a message, describe what changed.
     - start commit message met wat je gedaan hebt;
       - `added:` - added new features/files
       - `modified:` - modified something that was already implemented
       - `removed:` - removed file/feature
       - `chore:` - small fixes, like removing ',' from docs,...
     - examples:
       - "I added the reverse proxy config file to `/src/vagrant/provision/files/` for the rp server and changed my provisioning script"
         - `added(rp): added reverse proxy configuration`
       - "I changed the database from mysql to mariadb in the provisioning for the db server"
         - `modified(db): changed db from mysql to mariadb`
       - "I removed the documentation of a feature that does not exist anymore in the active directory."
         - `removed(ad): removed documentation of <feature>`
       - "I changed some small parts in the docs, like changing header value, changing table header labels. Over multiple docs."
         - `chore(docs): Cleaned up some docs; changing header values, changing table header labels`

5. Deadlines
   - Interne deadlines liggen minstens 2 dagen vóór de officiële deadline.
   - Taken die niet op tijd afgewerkt geraken, worden zo snel mogelijk gemeld aan de groep.

6. Conflict & Problemen
   - Problemen worden eerst onderling besproken. Fysieke confrontaties worden vervangen door een volwassen gesprek (ook al klinkt de parking soms verleidelijk).
   - Indien nodig wordt een neutrale derde (docent/tutor) betrokken.
   - Feedback wordt constructief en respectvol gegeven.
