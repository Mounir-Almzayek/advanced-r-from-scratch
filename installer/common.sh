#!/usr/bin/env bash
# Shared Unix helper. No elevated Git or R commands.
set -euo pipefail
REPO_URL='https://github.com/Mounir-Almzayek/advanced-r-from-scratch.git'
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }
log() { printf '\n==> %s\n' "$*"; }
download() {
  curl --fail --location --silent --show-error --retry 3 --connect-timeout 20 --proto '=https' --proto-redir '=https' --output "$2" "$1"
  test -s "$2" || die "Empty download: $1"
}
as_admin() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }
setup_repo() {
  local desktop="$1" destination origin branch upstream
  [ -n "$desktop" ] && [ -d "$desktop" ] || die "Desktop directory unavailable: $desktop"
  destination="$desktop/advanced-r-from-scratch"
  export GIT_TERMINAL_PROMPT=0
  if [ -e "$destination" ] || [ -L "$destination" ]; then
    [ -d "$destination/.git" ] && [ ! -L "$destination" ] || die "Existing folder is not the expected Git checkout; left untouched: $destination"
    origin=$(git -C "$destination" remote get-url origin) || die "Existing folder has no origin."
    case "$origin" in
      "$REPO_URL"|${REPO_URL%.git}) ;;
      *) die "Existing folder has another origin; left untouched." ;;
    esac
    branch=$(git -C "$destination" symbolic-ref --short HEAD 2>/dev/null || true)
    local changes
    changes=$(git -C "$destination" status --porcelain --untracked-files=all) || die "Cannot inspect existing checkout."
    if [ -n "$changes" ] || [ "$branch" != main ]; then
      log "Existing work or another branch detected; preserving it without updating."
    else
      git -C "$destination" fetch origin main
      upstream=$(git -C "$destination" rev-parse FETCH_HEAD)
      if git -C "$destination" merge-base --is-ancestor HEAD "$upstream"; then
        git -C "$destination" merge --ff-only "$upstream"
      else
        log "Local commits differ from origin/main; preserving them without merging."
      fi
    fi
  else
    git clone --branch main --origin origin "$REPO_URL" "$destination"
  fi
  [ -f "$destination/run_all.R" ] && [ -f "$destination/README.md" ] || die "Course files missing."
  COURSE_DIR="$destination"
  log "Course: $COURSE_DIR"
}
verify_r() {
  "$RSCRIPT" --vanilla "./verify-R.R"
  # Resolve R from the exact Rscript used in the smoke test, not another PATH entry.
  R_HOME_SELECTED=$("$RSCRIPT" --vanilla -e 'cat(R.home())')
  R_EXEC="$R_HOME_SELECTED/bin/R"
  [ -x "$R_EXEC" ] || die "Matching R executable not found: $R_EXEC"
  "$R_EXEC" --version
  export RSTUDIO_WHICH_R="$R_EXEC"
  export PATH="$R_HOME_SELECTED/bin:$PATH"
  log "RStudio session R: $RSTUDIO_WHICH_R"
}
make_project() {
  PROJECT_FILE="$COURSE_DIR/Advanced-R.Rproj"
  if [ ! -e "$PROJECT_FILE" ] && [ ! -L "$PROJECT_FILE" ]; then
    (set -C; printf '%s\n' 'Version: 1.0' 'RestoreWorkspace: No' 'SaveWorkspace: No' 'AlwaysSaveHistory: Default' 'Encoding: UTF-8' > "$PROJECT_FILE")
    local exclude="$COURSE_DIR/.git/info/exclude"
    if ! grep -Fxq "/Advanced-R.Rproj" "$exclude" 2>/dev/null; then printf "\n/Advanced-R.Rproj\n" >> "$exclude"; fi
  fi
}
