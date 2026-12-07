# Suite di test

Test automatici per la suite `rclone-automation-suite`. Non toccano Google Drive: usano stub di `rclone` e alberi temporanei. L'unica eccezione è `test_40_flags.sh`, che usa una coppia locale usa-e-getta con il vero `rclone`.

## Esecuzione

```bash
./tests/run_all.sh            # tutti i test
./tests/run_all.sh bisync     # solo i test con "bisync" nel nome
./tests/run_all.sh --keep     # mantiene le directory temporanee
```

Il runner termina con codice `0` se tutti i test passano, `1` altrimenti. Ogni test stampa `ok`, `FAIL` o `skip` per singola verifica.

## Requisiti

- `bash`, `sed`, `grep`, `flock` (util-linux), `lsof`, `inotifywait` (inotify-tools);
- `rclone` solo per `test_40_flags.sh` (se manca, il test viene saltato);
- `systemd-analyze` facoltativo, usato da `test_00_static.sh`.

## Copertura

| File | Cosa verifica |
|---|---|
| `test_00_static.sh` | presenza file, `bash -n`, contenuto delle unità systemd, file `.env`, flag di auto-riparazione e di protezione delle cancellazioni, riferimenti a `scripts/` e `config/`, assenza di `utility/`, `legacy/`, `docs/`, presenza di `scripts/lib/common.sh`, `systemd-analyze verify` |
| `test_05_common.sh` | contratti di `scripts/lib/common.sh`: costanti di exit, validazione dei path, percorsi e preparazione delle directory, `run_rclone`, marker `.blocked`, gate `lsof`, controlli su remote e filesystem locale, formato di log e di notifica (livelli, multiriga, soglia `NOTIFY_MIN_LEVEL`) |
| `test_10_bisync.sh` | validazione argomenti, remote non configurato, directory mancante, lock 201/200, file aperti, run normale, exit 1, exit 7 con resync ok/ko, connettività, log |
| `test_15_sync.sh` | validazione argomenti, run normale, lock 201/202, errori classificati, cancellazioni oltre soglia, presenza di `--max-delete` e `--backup-dir` |
| `test_20_watcher.sh` | gate `lsof`, ripresa alla chiusura, evento durante la run, debounce, eventi transitori ignorati (`workspace.json`), retry automatico senza nuovi eventi, rispetto del cooldown, cleanup di FIFO e `inotifywait` |
| `test_25_healing.sh` | classificazione degli errori (`too_many_deletes`, `retryable`, `auth`, `rate_limit`, `network`, `critical`, `other`), cooldown 15m/1h/6h/24h, firma dei filtri, analisi del danno, merge newest-wins, guard e quarantena, deduplica delle notifiche, assenza di auto-innesco |
| `test_30_setup_contract.sh` | contratto di `setup.sh`/`unsetup.sh`: directory, file di esclusione, `RCLONE_TEST`, rimozione dei wrapper legacy, logrotate utente, unità, linger, script, modulo `lib/common.sh` e pulizia delle righe cron legacy |
| `test_40_flags.sh` | `--conflict-resolve newer` e `--resync-mode newer` (provati appendendoli alla riga di comando, che vince sul blocco che usa `path1`) e fallback con mtime uguali su coppia locale |

I test dei moduli copiano i file reali (`scripts/lib/common.sh` più l'entrypoint da testare) in una directory temporanea e sovrascrivono `RCLONE_BIN`, `RCLONE_CONFIG_DIR` e `NOTIFY_ENABLED`: nessun `sed` sui sorgenti, quindi il codice verificato è quello che finisce in `~/.bin`.

## Test che richiedono root

L'installazione reale non viene eseguita automaticamente: `setup.sh` modifica `~/.config/systemd/user`, `/etc/logrotate.d` e il crontab. Il test di contratto verifica i passaggi; il test end-to-end va eseguito manualmente seguendo la sezione 9.5 di `AGENTS.md`:

```bash
sudo ./setup.sh
systemctl --user list-timers --all | grep rclone
systemctl --user status rclone-bisync-watcher@gdrive-f4frank.service
sudo ./unsetup.sh
```

Impostare `RUN_ROOT_TESTS=1` abilita solo il messaggio informativo nel test di contratto; non esegue operazioni privilegiate.

## Variabili utili

| Variabile | Effetto |
|---|---|
| `KEEP_TMP=1` | mantiene le directory temporanee per il debug |
| `TMPDIR` | directory base per i file temporanei |
| `TEST_TMP` | usa una directory specifica per un singolo test |
| `RUN_ROOT_TESTS=1` | abilita il promemoria del test root in `test_30` |
