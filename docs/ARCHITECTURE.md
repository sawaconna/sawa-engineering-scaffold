# Scaffold architecture

The scaffold separates policy from entry points:

- `scripts/lib/common.sh` is the single source of truth for SAWA identity, owner,
  remote, branch, authentication, and commit-message checks; policy values come
  from `scaffold.config`.
- `scripts/lib/sync.sh` performs customization-aware adoption and updates using
  Git blob hashes recorded in `.sawa-scaffold-manifest`.
- `scripts/git/` provides explicit setup and verification commands.
- `.githooks/` calls the same shared checks at commit and push boundaries.
- `scripts/bootstrap.sh` installs repository-local settings and reports readiness.
- `scripts/doctor.sh` diagnoses the workstation and repository without changing it.
- `scripts/adopt.sh` and `scripts/update.sh` manage the consumer lifecycle while
  merging supported line-based files and preserving project customizations.
- `templates/` contains reusable collaboration artifacts.

All Git writes use `git config --local`. Scripts are portable Bash and avoid
destructive operations, package installation, and project-framework assumptions.

