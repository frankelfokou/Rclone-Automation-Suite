# android/termux-env.sh — ambiente Termux per la suite (da "source", non da eseguire).
#
# Gli script di scripts/ sono già parametrizzati (common.sh:192-196): qui si
# sovrascrivono solo i default Linux. Nessun file di scripts/ viene modificato.

ANDROID_DIR="${ANDROID_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
REPO_DIR="$(cd "${ANDROID_DIR}/.." && pwd)"

export RCLONE_BIN="${RCLONE_BIN:-rclone}"
export RCLONE_CONFIG_DIR="${RCLONE_CONFIG_DIR:-${HOME}/.config/rclone}"
export NOTIFY_BIN="${NOTIFY_BIN:-${ANDROID_DIR}/bin/notify-send}"
export NOTIFY_APP="${NOTIFY_APP:-Rclone Script}"

# Lo shim accetta le opzioni di notify-send; se termux-api manca esce 0.
export NOTIFY_ENABLED="${NOTIFY_ENABLED:-1}"

# Wake lock e avvio automatico (Termux:Boot, cronie) restano manuali: qui solo
# ambiente. Vedi android/IMPLEMENTATION.md §6.

# La rotazione dei log la fa già common.sh dove serve: qui non si duplica.
