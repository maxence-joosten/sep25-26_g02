# Testplan

:exclamation: **Let op**: Dit voorbeeld is het **absolute minimum** dat we verwachten. Jouw actuele testdocumenten zijn best meer uitgebreid en gedetailleerder! Er mag geen verwarring of ruimte voor interpretatie zijn.

- Auteur(s) testplan: Tuur Lammens

## note (tl)

### Dest can ping to

| dest   | to         |
| ------ | ---------- |
| router | everything |

#todo voor kobe - afwerken xx

## Test: Can the router ping everything?

Test procedure:

1. Open de console-connectie van de switch
2. Voer het commando `ping 127.0.0.1` uit in het Powershell venster. Gebruik niet `localhost`, want dan zou het kunnen dat IPv6 wordt getest (`::1`) i.p.v. IPv4.

Verwacht resultaat:

- Alle pings zijn succesvol.
- De round trip times zijn telkens bijna instant (minder dan 1 ms).

  ![Ping localhost gelukt](./img/ping-localhost-correct.png)
