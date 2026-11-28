# Design

## Context

Vedi `proposal.md` - Why. `scripts/lib/common.sh` è già parametrizzato:
`RCLONE_BIN`, `RCLONE_CONFIG_DIR`, `NOTIFY_BIN` sono sovrascrivibili da ambiente
(`common.sh:192-196`) e `scripts/` non contiene path Termux-specifici oltre ai
default. La documentazione delle modifiche necessarie è in
`android/IMPLEMENTATION.md`.

## Goals / Non-Goals

**Goals:**

- Una sola copia della logica di sincronizzazione (`scripts/`), zero fork.
- Un punto unico di adattamento: variabili d'ambiente + shim notifiche.
- Test eseguibili su Linux, senza device Android.

**Non-Goals:**

- Installare pacchetti o configurare cron su Termux.
- Emulare Termux nei test.

## Decisions

- **Wrapper sottili invece di copie adattate**: i file in `scripts/` sono ~1700
  righe; una copia diventerebbe una seconda verità da mantenere allineata.
  - Perché: un fix di `common.sh` arriva su Android senza fare nulla.
  - Alternative scartate: fork completo di `scripts/` (deriva garantita);
    modificare `common.sh` con `if [ -d /data/data/com.termux ]` (sporca il
    codice condiviso con un caso di nicchia).
- **Shim `notify-send` invece di cambiare `send_notification`**: `common.sh`
  chiama `"$NOTIFY_BIN" -u <urgenza> -i <icona> -a <app> <titolo> <messaggio>`;
  uno shim che accetta quella forma e traduce in `termux-notification` chiude il
  caso senza toccare il modulo condiviso.
  - Perché: nessuna riga modificata fuori da `android/`.
  - Alternative scartate: `NOTIFY_BIN=termux-notification` diretto (opzioni
    incompatibili: `-u/-i/-a` non esistono).
- **Test su Linux con un finto `termux-notification`**: si verifica il mapping
  degli argomenti con un eseguibile fittizio che scrive argv su file.
  - Perché: il comportamento dello shim è deterministico e non serve Android.

## Risks / Trade-offs

- Il bus D-Bus impostato da `common.sh:334` resta in ambiente: innocuo su
  Termux, nessuno lo legge.
- I default Linux (`/usr/bin/rclone`, `/home/frankel/...`) restano nel modulo:
  corretti per Linux, irrilevanti qui perché i wrapper li sovrascrivono sempre.
- Test non coprono un device reale: la validazione su telefono resta manuale e
  va dichiarata come tale.
