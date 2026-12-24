#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
[ "$(uname -s)" = Linux ] || die "Use this launcher on Linux only."
[ "$(id -u)" != 0 ] || die "Run as your desktop user, not root. sudo is used only for installation."
[ -r /etc/os-release ] || die "Cannot detect Linux distribution."
source /etc/os-release
arch=$(uname -m)
studio=$(command -v rstudio || true)
case "${ID:-}:${VERSION_ID:-}" in
  ubuntu:22.04|ubuntu:24.04|ubuntu:26.04|debian:13*) pkg=deb ;;
  linuxmint:21*|linuxmint:22*) pkg=deb ;;
  fedora:*|rhel:9*|rhel:10*|rocky:9*|rocky:10*|almalinux:9*|almalinux:10*) pkg=rpm ;;
  *) die "Unsupported automatic install on ${PRETTY_NAME:-Linux}; supported: Ubuntu 22/24/26, Debian 13, Mint 21/22, Fedora, RHEL 9/10 compatible." ;;
esac
[ "$arch" = x86_64 ] || die "Posit RStudio Desktop packages in this kit target x86_64; no arbitrary ARM emulation."
[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] || die "A graphical desktop session is required."
desktop=$(xdg-user-dir DESKTOP 2>/dev/null || true); desktop=${desktop:-"$HOME/Desktop"}
[ -d "$desktop" ] || mkdir -p "$desktop"
mkdir -p "$HOME/.local/state"
exec > >(tee -a "$HOME/.local/state/advanced-r-setup.log") 2>&1
tmp=$(mktemp -d "${TMPDIR:-/tmp}/advanced-r.XXXXXX"); trap 'rm -rf -- "$tmp"' EXIT
log "${PRETTY_NAME:-Linux} / $arch"
missing=()
command -v git >/dev/null 2>&1 || missing+=(git)
command -v curl >/dev/null 2>&1 || missing+=(curl)
if ! command -v Rscript >/dev/null 2>&1; then
  if [ "$pkg" = deb ]; then missing+=(r-base); else missing+=(R); fi
fi
if [ "${#missing[@]}" -gt 0 ]; then
  log "Installing missing distribution packages: ${missing[*]}"
  if [ "$pkg" = deb ]; then as_admin apt-get update; as_admin apt-get install -y "${missing[@]}"
  else as_admin dnf install -y "${missing[@]}"; fi
fi
git --version; RSCRIPT=$(command -v Rscript) || die "Rscript unavailable."
verify_r
if [ -z "$studio" ]; then
  log "Installing RStudio Desktop 2026.12.1 from Posit."
  if [ "$pkg" = deb ]; then
    f="$tmp/rstudio.deb"; download 'https://download1.rstudio.org/electron/jammy/amd64/rstudio-2026.12.1-304-amd64.deb' "$f"
    [ "$(dpkg-deb -f "$f" Package)" = rstudio ] || die "Unexpected package."
    as_admin apt-get install -y "$f"
  else
    f="$tmp/rstudio.rpm"; download 'https://download1.rstudio.org/electron/rhel9/x86_64/rstudio-2026.12.1-304-x86_64.rpm' "$f"
    [ "$(rpm -qp --qf '%{NAME}' "$f")" = rstudio ] || die "Unexpected package."
    as_admin dnf install -y "$f"
  fi
  studio=$(command -v rstudio || true)
fi
[ -n "$studio" ] && [ -x "$studio" ] || die "RStudio unavailable."
setup_repo "$desktop"
make_project
if [ "${R_SETUP_CI:-0}" = 1 ]; then log "CI: verified executable exists: $studio"; exit 0; fi
log "Setup complete. Opening your course in RStudio."
nohup "$studio" "$PROJECT_FILE" >/dev/null 2>&1 &
