# Modular `dots` implementation plan

**Goal:** implement `docs/superpowers/specs/2026-12-27-dots-modular-design.md`.

**Constraints:** bash 3.2, `shellcheck` clean, exit codes 0/1/2, tests never
touch the real `$HOME` or package managers. Executed inline, tests first.

- [x] **1. Tests:** write `tests/dots.bats`: fixture copy of the repo, temporary
  `$HOME`, stub commands. Run against the old script; new behaviour must fail.
- [x] **2. `lib/common.sh`:** `log`, `warn`, `die` (1), `usage_error` (2),
  `os_name`, `run_root`, `in_list`.
- [x] **3. `lib/backup.sh`:** `new_backup_dir [suffix]`, `snapshot_paths dest path...`,
  `backup_component`, `backup_list`, `backup_restore`.
- [x] **4. `lib/base.sh`:** `base_entries`, `base_install`, `base_remove`, `base_show`.
- [x] **5. `lib/cloud.sh`:** `cloud_dest provider`, `cloud_install`, `cloud_remove`
  (uses `snapshot_paths`), `cloud_show`.
- [x] **6. `lib/pkg.sh`:** `pkg_validate`, `pkg_install`, `pkg_remove`, `pkg_show`.
- [x] **7. `dots`:** replace with usage and dispatch.
- [x] **8. Finish:** `make test`, README, CLAUDE.md, full test run.
- [ ] **9. Docker check:** run `make` (Docker was not running on 2026-12-27).
