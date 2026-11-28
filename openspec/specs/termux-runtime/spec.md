# termux-runtime Specification

## Purpose

Rendere la suite eseguibile su Termux riusando gli script di `scripts/` senza
modificarli: l'adattamento sta nell'ambiente e in un unico shim di notifica.

## Requirements

### Requirement: Esecuzione su Termux

La suite SHALL offrire un wrapper per ciascuno script di sincronizzazione
(`rclone_bisync.sh`, `rclone_sync.sh`) che imposta l'ambiente Termux e delega
allo script originale.

#### Scenario: Wrapper senza argomenti

- **WHEN** si esegue `android/rclone_bisync_termux.sh` senza argomenti
- **THEN** il comando esce con codice diverso da zero e non invoca `rclone`

#### Scenario: Sintassi dei file Android

- **WHEN** si esegue `bash -n` su ogni file `.sh` sotto `android/`
- **THEN** nessun file produce errori di sintassi

### Requirement: Notifiche compatibili con Termux

Il comando di notifica usato dagli script SHALL essere sostituibile con uno shim
che accetta le opzioni di `notify-send` (`-u`, `-i`, `-a`) e chiama
`termux-notification`.

#### Scenario: Mapping urgenza e contenuto

- **WHEN** lo shim riceve `-u critical -i dialog-error -a "Rclone Script"
  "Rclone [ERROR]" "quota esaurita"`
- **THEN** invoca `termux-notification` con `--title "Rclone [ERROR]"`,
  `--content "quota esaurita"` e priorità alta

#### Scenario: Termux API assente

- **WHEN** `termux-notification` non è nel `PATH`
- **THEN** lo shim esce con codice 0 senza stampare nulla su stdout

### Requirement: Nessuna dipendenza Linux nella parte Android

I file sotto `android/` SHALL NOT richiedere `systemd`, `logrotate`, `sudo`,
`/usr/bin/rclone` o un bus D-Bus.

#### Scenario: Assenza di riferimenti Linux-only

- **WHEN** si cerca nei file di `android/` le stringhe `/usr/bin/rclone`,
  `systemctl`, `logrotate`, `sudo`
- **THEN** nessuna occorrenza compare nei file eseguibili (solo, eventualmente,
  nella documentazione)
