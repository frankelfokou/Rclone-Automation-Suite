# Tasks

<!-- Checklist eseguibile. L'apply conta solo le caselle `- [x]`: ogni altra
     forma resta aperta. Ogni voce cita un file o un comando reale; se non è
     verificabile, non è un task. -->

## 1. <!-- Nome del gruppo -->

- [ ] 1.1 <!-- `<path>` — cosa cambia e perché -->
- [ ] 1.2 <!-- ... -->

## 2. <!-- Nome del gruppo -->

- [ ] 2.1 <!-- ... -->

## Test e verifica

<!-- Il ponte tra gli scenari di specs/ e comandi veri: uno scenario senza riga
     qui è un task mancante. -->

| Scenario | Comando | Esito atteso |
| --- | --- | --- |
| <!-- S1 --> | `<!-- comando -->` | <!-- output, exit code --> |

## Chiusura

- [ ] ogni scenario della spec ha almeno una riga in *Test e verifica*
- [ ] `README.md` aggiornato se il comportamento visibile è cambiato
- [ ] `AGENTS.md` aggiornato se l'architettura o i comandi sono cambiati
- [ ] esito dei test riportato nel commit, non solo qui
