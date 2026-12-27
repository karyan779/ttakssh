#!/usr/bin/env bash
set -Eeuo pipefail

REPO_URL="${TTAKSSH_REPO_URL:-https://github.com/karyan779/ttakssh.git}"
WORKDIR="${TTAKSSH_WORKDIR:-$HOME/ttakssh-local}"
MODE="check"

usage() {
  cat <<'EOF'
Usage:
  bash run-local.sh              Clone/update and syntax-check only (safe default)
  bash run-local.sh --install    Run the repository installer after confirmation
  bash run-local.sh --help       Show this help

The --install mode can modify sshd_config, restart SSH, install services, and
change firewall/network settings. Use it only on a disposable/test VPS or after
backing up the machine.
EOF
}

case "${1:-}" in
  '') ;;
  --install) MODE="install" ;;
  --help|-h) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

command -v git >/dev/null 2>&1 || { echo 'git is required.' >&2; exit 1; }

if [[ -d "$WORKDIR/.git" ]]; then
  git -C "$WORKDIR" fetch --depth 1 origin main
  git -C "$WORKDIR" reset --hard origin/main
else
  rm -rf "$WORKDIR"
  git clone --depth 1 "$REPO_URL" "$WORKDIR"
fi

cd "$WORKDIR"
bash -n install.sh
bash -n menu.sh

printf '\nRepository: %s\nWorkdir: %s\n' "$REPO_URL" "$WORKDIR"
printf 'Syntax check: OK\n'

if [[ "$MODE" == check ]]; then
  echo 'No system changes were made.'
  echo 'To install on this machine, run:'
  printf '  sudo bash %q --install\n' "$WORKDIR/run-local.sh"
  exit 0
fi

[[ $EUID -eq 0 ]] || { echo 'Run install mode as root: sudo bash run-local.sh --install' >&2; exit 1; }
printf '\nWARNING: the installer can replace /etc/ssh/sshd_config and restart SSH.\n'
read -r -p 'Type INSTALL-TTAKSSH to continue: ' confirmation
[[ "$confirmation" == INSTALL-TTAKSSH ]] || { echo 'Cancelled. No system changes were made.'; exit 0; }

exec bash "$WORKDIR/install.sh"
