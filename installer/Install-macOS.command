#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
[ "$(uname -s)" = Darwin ] || die "Use this launcher on macOS only."
[ "$(id -u)" != 0 ] || die "Run as your normal user, not sudo."
os=$(sw_vers -productVersion); major=${os%%.*}
[[ "$major" =~ ^[0-9]+$ ]] || die "Cannot detect macOS version."
arch=$(uname -m)
[ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" != 1 ] || arch=arm64
case "$arch" in arm64|x86_64) ;; *) die "Unsupported architecture: $arch";; esac
[ "$major" -ge 11 ] || die "macOS below 11 is not supported by this kit."
log "macOS $os / $arch"
mkdir -p "$HOME/Library/Logs"
exec > >(tee -a "$HOME/Library/Logs/advanced-r-setup.log") 2>&1
tmp=$(mktemp -d "${TMPDIR:-/tmp}/advanced-r.XXXXXX")
mounted=''
cleanup() {
  if [ -n "$mounted" ]; then
    if ! hdiutil detach "$mounted" >/dev/null 2>&1; then
      printf 'Could not eject disk image at %s; eject it in Finder. Temporary files preserved.\n' "$mounted" >&2
      return
    fi
  fi
  # This directory was created by mktemp in this invocation.
  rm -rf -- "$tmp"
}
trap cleanup EXIT
# Existing tools are preserved. Old OS compatibility is pinned to Posit's matrix.
if [ "$major" -ge 15 ]; then studio_url='https://download1.rstudio.org/electron/macos/RStudio-2026.12.1-304.dmg'; rver=4.6.2
elif [ "$major" -ge 13 ]; then studio_url='https://s3.amazonaws.com/rstudio-ide-build/electron/macos/RStudio-2025.09.1-401.dmg'; rver=4.5.1
elif [ "$major" -eq 12 ]; then studio_url='https://s3.amazonaws.com/rstudio-ide-build/electron/macos/RStudio-2024.09.1-394.dmg'; rver=4.4.1
else studio_url='https://s3.amazonaws.com/rstudio-ide-build/electron/macos/RStudio-2023.09.1-494.dmg'; rver=4.3.1
fi
if [ "$major" -lt 15 ]; then
  printf 'This older macOS needs legacy versions of R/RStudio. Continue? [y/N] '
  read -r answer; [[ "$answer" == [yY] || "$answer" == [yY][eE][sS] ]] || die "Cancelled. Consider upgrading macOS."
fi
# Apple's Git stub is not a usable Git until Command Line Tools are installed.
if ! xcode-select -p >/dev/null 2>&1 && ! command -v /opt/homebrew/bin/git >/dev/null 2>&1 && ! command -v /usr/local/bin/git >/dev/null 2>&1; then
  log "Installing Apple Command Line Tools (includes Git). Complete the Apple prompt, then rerun this file."
  xcode-select --install || true
  exit 2
fi
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
git --version || die "Git is not available; complete Command Line Tools and rerun."
# Prefer the native official framework over Conda or an unrelated shell R.
RSCRIPT=''
if [ -x /Library/Frameworks/R.framework/Resources/bin/Rscript ]; then
  RSCRIPT=/Library/Frameworks/R.framework/Resources/bin/Rscript
else
  RSCRIPT=$(command -v Rscript || true)
fi
if [ -z "$RSCRIPT" ]; then
  if [ "$arch" = arm64 ] && [ "$rver" = 4.6.2 ]; then folder=sonoma-arm64; else folder=big-sur-$arch; fi
  pkg="$tmp/R.pkg"
  log "Installing R $rver ($arch)"
  download "https://cran.r-project.org/bin/macosx/$folder/base/R-$rver-$arch.pkg" "$pkg"
  # Published CRAN fingerprints for the current arm64 and Intel packages.
  if [ "$rver" = 4.6.2 ]; then
    if [ "$arch" = arm64 ]; then sha1=89f81b9fb203e5f713d74804aa03e729ae414a0b
    else sha1=a93eca903bb78fcfe67d851e24e0b83e54112db0; fi
    actual=$(shasum -a 1 "$pkg" | awk '{print $1}')
    [ "$actual" = "$sha1" ] || die "Downloaded R package does not match CRAN fingerprint."
  fi
  pkgutil --check-signature "$pkg" || die "Invalid R package signature."
  spctl --assess --type install --verbose "$pkg" || die "macOS rejected the R installer."
  as_admin /usr/sbin/installer -pkg "$pkg" -target /
  RSCRIPT=/Library/Frameworks/R.framework/Resources/bin/Rscript
fi
[ -x "$RSCRIPT" ] || die "Rscript not found."
verify_r
r_arch=$("$RSCRIPT" --vanilla -e 'cat(R.version$arch)')
case "$arch:$r_arch" in
  arm64:aarch64|arm64:arm64|x86_64:x86_64) ;;
  *) die "R architecture ($r_arch) does not match Mac ($arch). Install native R from CRAN or select a compatible version; existing R was preserved." ;;
esac
studio=''
for app in /Applications/RStudio.app "$HOME/Applications/RStudio.app"; do [ ! -d "$app" ] || { studio="$app"; break; }; done
if [ -z "$studio" ]; then
  log "Installing RStudio Desktop"
  dmg="$tmp/RStudio.dmg"; download "$studio_url" "$dmg"
  if [ "$major" -ge 15 ]; then
    actual=$(shasum -a 256 "$dmg" | awk '{print $1}')
    [ "$actual" = 69823c2f86543ddf6cece2f5afecbc2ccd762fb3c588e2546d4e0b86a260f0c8 ] || die "RStudio image differs from the reviewed release."
  fi
  hdiutil verify "$dmg"
  mountpoint="$tmp/mount"; mkdir "$mountpoint"
  hdiutil attach -readonly -nobrowse -mountpoint "$mountpoint" "$dmg"
  mounted="$mountpoint"
  [ -d "$mounted/RStudio.app" ] || die "RStudio.app missing from disk image."
  codesign --verify --deep --strict "$mounted/RStudio.app"
  spctl --assess --type execute --verbose "$mounted/RStudio.app" || die "macOS rejected RStudio."
  [ ! -e /Applications/RStudio.app ] || die "RStudio appeared during installation; rerun."
  as_admin ditto "$mounted/RStudio.app" /Applications/RStudio.app
  studio=/Applications/RStudio.app
fi
[ -x "$studio/Contents/MacOS/RStudio" ] || [ -x "$studio/Contents/MacOS/rstudio" ] || die "RStudio executable not found."
# Do not claim the environment reached an already-running IDE.
if pgrep -x RStudio >/dev/null 2>&1 || pgrep -x rstudio >/dev/null 2>&1; then
  die "Close RStudio normally (save your work) and rerun so it receives the tested R environment."
fi
setup_repo "$HOME/Desktop"
make_project
if [ "${R_SETUP_CI:-0}" = 1 ]; then log "CI: verified executable exists: $studio"; exit 0; fi
log "Tools and course verified. Starting RStudio; confirm the Console check."
# Direct process launch carries the tested R environment into the IDE.
studio_exec="$studio/Contents/MacOS/RStudio"
[ -x "$studio_exec" ] || studio_exec="$studio/Contents/MacOS/rstudio"
nohup "$studio_exec" "$PROJECT_FILE" >>"$HOME/Library/Logs/advanced-r-rstudio.log" 2>&1 </dev/null &
studio_pid=$!
sleep 3
kill -0 "$studio_pid" 2>/dev/null || die "RStudio exited early. See ~/Library/Logs/advanced-r-rstudio.log."
log 'RStudio process started. In its Console run: R.home(); R.version.string; 2+2'
