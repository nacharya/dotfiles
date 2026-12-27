# shellcheck shell=bash
#
# cloud: starter configs for the cloud CLIs, from cloud/<provider>/.
# To add a provider, add it to CLOUD_PROVIDERS and cloud_dest.

CLOUD_PROVIDERS="aws azure gcloud"

# Where a provider's config lives, relative to $HOME.
cloud_dest() {
  case $1 in
    aws) echo ".aws" ;;
    azure) echo ".azure" ;;
    gcloud) echo ".config/gcloud" ;;
    *) return 1 ;;
  esac
}

# Print the providers to act on: the ones named, or all of them.
cloud_select() {
  local provider
  if [ $# -eq 0 ]; then
    echo "$CLOUD_PROVIDERS"
    return
  fi
  for provider in "$@"; do
    cloud_dest "$provider" >/dev/null ||
      usage_error "unknown cloud provider: $provider (choose from: $CLOUD_PROVIDERS)"
  done
  echo "$*"
}

# Copy each provider's config into place. Never overwrites.
cloud_install() {
  local providers provider dest failed=0
  providers=$(cloud_select "$@") || exit $?
  for provider in $providers; do
    dest="$HOME/$(cloud_dest "$provider")"
    if path_exists "$dest"; then
      log "$provider: $dest already exists, skipped"
    elif mkdir -p "$(dirname "$dest")" && cp -R "$DOTS_DIR/cloud/$provider" "$dest"; then
      log "$provider: installed to $dest"
    else
      warn "$provider: could not install to $dest"
      failed=1
    fi
  done
  [ "$failed" -eq 0 ] || die "some cloud configs could not be installed"
}

# Back up, then delete. These folders can hold live credentials, so nothing is
# deleted unless the backup verified.
cloud_remove() {
  local providers provider dest backup failed=0
  providers=$(cloud_select "$@") || exit $?
  backup=$(new_backup_dir -pre-remove)
  for provider in $providers; do cloud_dest "$provider"; done |
    snapshot_paths "$backup" || die "backup failed; nothing removed"
  if [ ! -d "$backup" ]; then
    log "Nothing to remove for: $providers"
    return
  fi
  log "Backed up to $backup"

  for provider in $providers; do
    dest=$(cloud_dest "$provider")
    path_exists "$HOME/$dest" || continue
    if rm -rf "${HOME:?}/$dest"; then
      log "$provider: removed ~/$dest"
    else
      warn "$provider: could not remove ~/$dest"
      failed=1
    fi
  done
  log "To undo: ./dots restore $(basename "$backup")"
  [ "$failed" -eq 0 ] || die "some cloud configs could not be removed"
}

cloud_show() {
  local providers provider dest state
  providers=$(cloud_select "$@") || exit $?
  log "cloud"
  for provider in $providers; do
    dest=$(cloud_dest "$provider")
    state=missing
    if path_exists "$HOME/$dest"; then state=installed; fi
    printf '  %-16s %-10s ~/%s\n' "$provider" "$state" "$dest"
  done
}
