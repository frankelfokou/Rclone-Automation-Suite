#!/usr/bin/env bash
# Test della parte Android: girano su Linux, senza device e senza rete.
# Il finto `termux-notification` registra argv; il finto `rclone` fa da canarino.

set -u

cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

pass=0
fail=0
ok() {
    if [ "$2" = "1" ]; then
        pass=$((pass + 1))
        printf '  ok   %s\n' "$1"
    else
        fail=$((fail + 1))
        printf '  FAIL %s\n' "$1"
    fi
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"

printf '#!/usr/bin/env bash\necho called >> "%s"\n' "$tmp/marker" >"$tmp/bin/rclone"
printf '#!/usr/bin/env bash\nprintf "%%s\\n" "$@" > "%s"\n' "$tmp/notify-args" >"$tmp/bin/termux-notification"
chmod +x "$tmp/bin/rclone" "$tmp/bin/termux-notification"

echo "1) sintassi"
syntax_ok=1
for f in android/*.sh android/bin/* android/tests/*.sh; do
    [ -f "$f" ] || continue
    if ! bash -n "$f" 2>/dev/null; then
        echo "       errore di sintassi: $f"
        syntax_ok=0
    fi
done
ok "bash -n su tutti i file di android/" "$syntax_ok"

echo "2) wrapper senza argomenti"
for w in android/rclone_bisync_termux.sh android/rclone_sync_termux.sh; do
    rm -f "$tmp/marker"
    target="$(basename "$w" _termux.sh)"
    out="$(PATH="$tmp/bin:$PATH" RCLONE_CONFIG_DIR="$tmp/cfg-$(basename "$w")" \
        bash "$w" 2>&1)"
    code=$?
    ok "$(basename "$w"): exit != 0 e diverso da 127" \
        "$([ "$code" -ne 0 ] && [ "$code" -ne 127 ] && echo 1 || echo 0)"
    # 127 vorrebbe dire "exec fallito": il wrapper non sarebbe arrivato allo script
    ok "$(basename "$w"): l'exec arriva a scripts/${target}.sh" \
        "$(printf '%s' "$out" | grep -q "scripts/${target}.sh" && echo 1 || echo 0)"
    ok "$(basename "$w"): rclone non invocato" \
        "$([ ! -e "$tmp/marker" ] && echo 1 || echo 0)"
done

echo "3) shim delle notifiche"
rm -f "$tmp/notify-args"
PATH="$tmp/bin:$PATH" bash android/bin/notify-send \
    -u critical -i dialog-error -a "Rclone Script" "Rclone [ERROR]" "quota esaurita" >/dev/null 2>&1
ok "shim esce 0" "$([ $? -eq 0 ] && echo 1 || echo 0)"
ok "shim passa --title" "$(grep -qx -- '--title' "$tmp/notify-args" 2>/dev/null && echo 1 || echo 0)"
ok "shim passa il titolo giusto" "$(grep -Fqx -- 'Rclone [ERROR]' "$tmp/notify-args" 2>/dev/null && echo 1 || echo 0)"
ok "shim passa --content" "$(grep -qx -- '--content' "$tmp/notify-args" 2>/dev/null && echo 1 || echo 0)"
ok "shim passa il messaggio giusto" "$(grep -qx -- 'quota esaurita' "$tmp/notify-args" 2>/dev/null && echo 1 || echo 0)"
ok "shim mappa critical su --priority high" "$(grep -qx -- 'high' "$tmp/notify-args" 2>/dev/null && echo 1 || echo 0)"

out="$(PATH=/nonexistent "$BASH" android/bin/notify-send -u normal "t" "m" 2>/dev/null)"
code=$?
ok "termux-api assente: exit 0 silenzioso" "$([ "$code" -eq 0 ] && [ -z "$out" ] && echo 1 || echo 0)"

echo "4) nessuna dipendenza Linux"
# Solo gli eseguibili: questo file di test contiene i pattern per costruzione.
hits="$(grep -nE '/usr/bin/rclone|systemctl|logrotate|sudo' android/*.sh android/bin/* 2>/dev/null)"
ok "nessun riferimento a systemd/logrotate/sudo//usr/bin/rclone" "$([ -z "$hits" ] && echo 1 || echo 0)"
[ -z "$hits" ] || printf '%s\n' "$hits"

printf '\n%d ok, %d fail\n' "$pass" "$fail"
[ "$fail" -eq 0 ] || exit 1
