#!/data/data/com.termux/files/usr/bin/bash
# Wrapper Termux per scripts/rclone_bisync.sh.
# Adatta solo l'ambiente: la logica resta in un unico posto.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=termux-env.sh
. "${HERE}/termux-env.sh"

exec "${HERE}/../scripts/rclone_bisync.sh" "$@"
