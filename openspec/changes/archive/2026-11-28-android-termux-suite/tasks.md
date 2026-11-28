# Tasks

## 1. Ambiente e wrapper

- [x] 1.1 `android/termux-env.sh`: esporta `RCLONE_BIN=rclone`, `RCLONE_CONFIG_DIR=$HOME/.config/rclone`, `NOTIFY_BIN=$ANDROID_DIR/bin/notify-send`
- [x] 1.2 `android/rclone_bisync_termux.sh`: source dell'env e `exec` di `scripts/rclone_bisync.sh "$@"`
- [x] 1.3 `android/rclone_sync_termux.sh`: idem per `scripts/rclone_sync.sh`

## 2. Notifiche

- [x] 2.1 `android/bin/notify-send`: parsing `-u/-i/-a`, mapping priorità, chiamata a `termux-notification`, exit 0 se assente
- [x] 2.2 `chmod +x` sui tre file eseguibili

## 3. Test

- [x] 3.1 `android/tests/run_android_tests.sh`: `bash -n` su tutti i `.sh` di `android/`
- [x] 3.2 Test wrapper senza argomenti: exit ≠ 0, `rclone` non invocato
- [x] 3.3 Test shim con finto `termux-notification`: argv attesi e priorità alta su `critical`
- [x] 3.4 Test grep: nessun `/usr/bin/rclone`, `systemctl`, `logrotate`, `sudo` nei file eseguibili di `android/`

## 4. Documentazione

- [x] 4.1 `android/IMPLEMENTATION.md`: §8 riscritta sull'uso reale, banner in testa che dichiara superate le sezioni 2-6 (wrapper invece del fork)
- [x] 4.2 `README.md` e `AGENTS.md` §3.4: albero con i nuovi file Android

## Test e verifica

| Scenario | Comando | Esito atteso |
| --- | --- | --- |
| Wrapper senza argomenti | `bash android/rclone_bisync_termux.sh; echo $?` | codice ≠ 0, nessuna invocazione di `rclone` |
| Sintassi | `for f in android/*.sh android/bin/*; do bash -n "$f"; done` | nessun output |
| Mapping notifiche | `android/tests/run_android_tests.sh` | 15 ok, exit 0 |
| Termux API assente | `PATH=/usr/bin:/bin android/bin/notify-send -u normal "t" "m"; echo $?` | `0`, stdout vuoto |
| Nessuna dipendenza Linux | `rg -n "/usr/bin/rclone\|systemctl\|logrotate\|sudo" android/*.sh android/bin/` | nessun risultato |
| Non-regressione | `bash tests/run_all.sh` | 8 file passati, 0 falliti |

## Chiusura

- [x] ogni scenario della spec ha almeno una riga in *Test e verifica*
- [x] `README.md` aggiornato se il comportamento visibile è cambiato
- [x] `AGENTS.md` aggiornato se l'architettura o i comandi sono cambiati
- [x] esito dei test riportato nel commit, non solo qui
