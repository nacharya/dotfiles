# shellcheck shell=bash
#
# Dated backups in ~/.xbackup/YYYYMMDD-HHMMSS/, mirroring $HOME
# (e.g. <backup>/.config/nvim, <backup>/.bash_profile).
#
# Snapshots taken automatically before a destructive command end in
# -pre-restore or -pre-remove. They are restored only when named.

BACKUP_ROOT="$HOME/.xbackup"

backup_help() {
  cat <<END
Usage: dots backup [base|cloud|all|list]    (default: base)

  Creates $BACKUP_ROOT/YYYYMMDD-HHMMSS/
  list   show the backups and what each one holds
END
}

restore_help() {
  cat <<END
Usage: dots restore [latest|<backup name>]    (default: latest)

  Replaces each path held in the backup. The current files are saved to
  $BACKUP_ROOT/<date>-pre-restore/ first.
END
}

# Paths, relative to $HOME, that a component manages.
backup_paths() {
  case $1 in
    base)
      base_entries | sed 's#^#.config/#'
      echo ".bash_profile"
      echo ".gitconfig"
      ;;
    cloud)
      local provider
      for provider in $CLOUD_PROVIDERS; do
        cloud_dest "$provider"
      done
      ;;
  esac
}

# new_backup_dir [suffix]: print an unused backup path.
new_backup_dir() {
  local dir
  dir="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)${1:-}"
  while [ -e "$dir" ]; do
    sleep 1
    dir="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)${1:-}"
  done
  echo "$dir"
}

# snapshot_paths <backup dir>: copy the paths read from stdin (relative to
# $HOME) into the backup and verify them. Missing paths are skipped.
snapshot_paths() {
  local dest=$1 path
  # backups can hold credentials, so keep them private
  mkdir -p "$BACKUP_ROOT" && chmod 700 "$BACKUP_ROOT" || return 1
  while IFS= read -r path; do
    path_exists "$HOME/$path" || continue
    if ! mkdir -p "$dest/$(dirname "$path")" ||
      ! cp -Rp "$HOME/$path" "$dest/$path" ||
      ! diff -rq "$HOME/$path" "$dest/$path" >/dev/null 2>&1; then
      warn "backup of ~/$path did not verify; left $dest for inspection"
      return 1
    fi
  done
}

# Save the paths read from stdin (relative to $HOME) before a remove command
# deletes them. Prints the backup dir, or nothing if none of the paths exist.
snapshot_before_remove() {
  local dest
  dest=$(new_backup_dir -pre-remove)
  snapshot_paths "$dest" || die "backup failed; nothing removed"
  if [ -d "$dest" ]; then echo "$dest"; fi
}

all_backups() {
  local dir
  for dir in "$BACKUP_ROOT"/[0-9]*-[0-9]*; do
    if [ -d "$dir" ]; then echo "$dir"; fi
  done
}

latest_backup() { all_backups | grep -v -- '-pre-' | tail -1; }

# Top-level paths a backup holds, e.g. .config/nvim .gitconfig .aws
backup_contents() {
  (
    cd "$1" || exit 1
    find . -mindepth 1 -maxdepth 1 -not -name .config
    if [ -d .config ]; then find ./.config -mindepth 1 -maxdepth 1; fi
  ) | sed 's#^\./##' | sort
}

backup_list() {
  local dirs dir
  dirs=$(all_backups)
  if [ -z "$dirs" ]; then
    log "No backups in $BACKUP_ROOT"
    return
  fi
  while IFS= read -r dir; do
    log "$(basename "$dir")  $(du -sh "$dir" | cut -f1)  $(backup_contents "$dir" | tr '\n' ' ')"
  done <<<"$dirs"
}

# backup_create <label> <component>...
backup_create() {
  local label=$1 dest component
  shift
  dest=$(new_backup_dir)
  for component in "$@"; do backup_paths "$component"; done |
    snapshot_paths "$dest" || die "backup failed"
  [ -d "$dest" ] || die "nothing to back up for: $label"
  log "Backed up $label to $dest"
  backup_contents "$dest" | sed 's#^#  ~/#'
}

backup_restore() {
  local name=$1 src safety paths path
  case $name in
    latest | base) src=$(latest_backup) ;;
    */* | .*) usage_error "not a backup name: $name" ;;
    *) src="$BACKUP_ROOT/$name" ;;
  esac
  if [ -z "$src" ] || [ ! -d "$src" ]; then
    die "no backup found ($name); see './dots backup list'"
  fi
  paths=$(backup_contents "$src")
  [ -n "$paths" ] || die "backup is empty: $src"

  safety=$(new_backup_dir -pre-restore)
  snapshot_paths "$safety" <<<"$paths" || die "could not save the current files; nothing restored"
  if [ -d "$safety" ]; then log "Current files saved to $safety"; fi

  while IFS= read -r path; do
    if ! rm -rf "${HOME:?}/$path" ||
      ! mkdir -p "$HOME/$(dirname "$path")" ||
      ! cp -Rp "$src/$path" "$HOME/$path"; then
      die "could not restore ~/$path; the previous files are in $safety"
    fi
    log "  restored ~/$path"
  done <<<"$paths"
  log "Restored from $src"
}
