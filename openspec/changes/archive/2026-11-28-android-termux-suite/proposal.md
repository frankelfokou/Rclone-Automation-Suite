# Proposal

## Why

`android/IMPLEMENTATION.md` descrive l'adattamento a Termux, ma in `android/` non
c'è nessuno script: la sezione 8 del documento cita `rclone_bisync_termux.sh`,
che non esiste. Oggi la suite gira solo su Linux con systemd, `/usr/bin/rclone`
e `notify-send`.

## What Changes

| Prima | Dopo |
| --- | --- |
| `android/` contiene solo la documentazione | `android/` contiene due wrapper eseguibili e uno shim per le notifiche |
| gli script richiamano `/usr/bin/rclone` e `notify-send` | i wrapper impostano `RCLONE_BIN=rclone` e `NOTIFY_BIN=<shim>` via ambiente, senza toccare `scripts/` |
| nessun test per la parte Android | `android/tests/run_android_tests.sh` verifica sintassi, assenza di dipendenze Linux e mapping delle notifiche |

## Capabilities

### New Capabilities

- `termux-runtime`: la suite è eseguibile su Termux con gli stessi script di
  `scripts/`, tramite ambiente e uno shim di notifica.

### Modified Capabilities

_nessuna_

## Impact

- Nuovi: `android/rclone_bisync_termux.sh`, `android/rclone_sync_termux.sh`,
  `android/termux-env.sh`, `android/bin/notify-send`,
  `android/tests/run_android_tests.sh`.
- Modificato: `android/IMPLEMENTATION.md` §8 (puntare ai file reali).
- Invariati: `scripts/`, `systemd/`, `config/`, `setup.sh`, `unsetup.sh`.

## Fuori scope

- Installazione dei pacchetti Termux (`pkg install`): resta documentata, non
  automatizzata.
- `cronie`/`termux-services`, Termux:Boot, wake lock: documentati, non creati.
- Rotazione manuale dei log: `common.sh` già ruota dove serve; non si duplica.
- Modifiche a `scripts/` per "comodità": se un wrapper non basta, serve un
  secondo change con la sua spec.
- Test su un dispositivo Android reale.
