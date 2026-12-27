# shellcheck shell=bash
#
# base: everything in config/, installed to ~/.config/, plus the
# ~/.bash_profile hook that loads xenv.

CONFIG_HOME="$HOME/.config"

# Names of the files and folders in config/, e.g. nvim, starship.toml
base_entries() {
  local entry
  for entry in "$DOTS_DIR"/config/*; do
    basename "$entry"
  done
}

base_install() {
  mkdir -p "$CONFIG_HOME" || die "could not create $CONFIG_HOME"
  cp -R "$DOTS_DIR"/config/* "$CONFIG_HOME" || die "could not copy configs to $CONFIG_HOME"
  log "Installed configs to $CONFIG_HOME"
  generate_luarc
  install_bash_profile
}

# Add the xenv hook to ~/.bash_profile, unless it is already there.
install_bash_profile() {
  local profile="$HOME/.bash_profile"
  if [ -f "$profile" ] && grep -q "xenv/xbashrc" "$profile"; then
    return
  fi
  cat "$DOTS_DIR/env/bash_profile" >>"$profile" || die "could not update $profile"
  log "Added the xenv hook to $profile"
}

# Generate .luarc.json for lua-language-server from the local Neovim, so the
# paths are right on every machine (Homebrew, /opt/nvim-linux-*, Docker).
# Written to ~/.config/nvim (Neovim, or Claude Code started there) and to the
# repo root (Claude Code started in this repo). Both are gitignored.
generate_luarc() {
  local runtime data
  if ! command -v nvim >/dev/null 2>&1; then
    warn "nvim not found, skipping .luarc.json"
    return
  fi
  runtime=$(nvim --clean --headless -c 'lua io.write(vim.env.VIMRUNTIME)' -c q 2>/dev/null)
  data=$(nvim --clean --headless -c 'lua io.write(vim.fn.stdpath("data"))' -c q 2>/dev/null)
  if [ -z "$runtime" ]; then
    warn "could not read VIMRUNTIME, skipping .luarc.json"
    return
  fi
  # Homebrew reports the versioned Cellar path, which vanishes after
  # `brew upgrade neovim`; use the stable opt/ link instead.
  runtime=$(printf '%s' "$runtime" | sed -E 's#/Cellar/neovim/[^/]+/#/opt/neovim/#')

  write_luarc "$CONFIG_HOME/nvim" "" "$runtime" "$data"
  write_luarc "$DOTS_DIR" "config/nvim/" "$runtime" "$data"
}

# write_luarc <target dir> <prefix of the nvim lua/ folder> <runtime> <data dir>
write_luarc() {
  local dir=$1 prefix=$2 runtime=$3 data=$4
  if ! cat >"$dir/.luarc.json" <<END; then
{
  "\$schema": "https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json",
  "runtime": {
    "version": "LuaJIT",
    "path": ["${prefix}lua/?.lua", "${prefix}lua/?/init.lua"]
  },
  "diagnostics": { "globals": ["vim"] },
  "workspace": {
    "library": ["$runtime", "\${3rd}/luv/library", "$data/lazy"],
    "checkThirdParty": false
  },
  "telemetry": { "enable": false }
}
END
    warn "could not write $dir/.luarc.json"
    return
  fi
  log "Wrote $dir/.luarc.json"
}

# Back up, then delete. The configs can hold local-only files, such as
# xenv/.env, so nothing is deleted unless the backup verified.
base_remove() {
  local entry file backup failed=0
  backup=$(base_entries | sed 's#^#.config/#' | snapshot_before_remove) || exit $?
  if [ -z "$backup" ]; then
    log "Nothing to remove for: base"
    return
  fi
  log "Backed up to $backup"

  for entry in $(base_entries); do
    path_exists "$CONFIG_HOME/$entry" || continue
    if [ "$entry" = git ]; then
      # ~/.config/git also holds the user's own files: delete only ours
      for file in "$DOTS_DIR"/config/git/*; do
        rm -f "$CONFIG_HOME/git/$(basename "$file")" || failed=1
      done
      rmdir "$CONFIG_HOME/git" 2>/dev/null
    else
      rm -rf "${CONFIG_HOME:?}/$entry" || failed=1
    fi
    log "Removed the $entry config"
  done
  log "To undo: ./dots restore $(basename "$backup")"
  [ "$failed" -eq 0 ] || die "some configs could not be removed"
}

base_show() {
  local entry
  log "base ($CONFIG_HOME)"
  for entry in $(base_entries); do
    if path_exists "$CONFIG_HOME/$entry"; then
      printf '  %-16s installed\n' "$entry"
    else
      printf '  %-16s missing\n' "$entry"
    fi
  done
}

# Show the files of one config, e.g. nvim
base_show_entry() {
  if path_exists "$CONFIG_HOME/$1"; then
    ls -l "$CONFIG_HOME/$1"
  else
    log "$CONFIG_HOME/$1 not found"
  fi
}
