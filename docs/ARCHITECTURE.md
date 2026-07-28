# Scaffold architecture

The scaffold separates policy from entry points:

- `scripts/lib/common.sh` is the single source of truth for SAWA identity, owner,
  remote, branch, authentication, and commit-message rules.
- `scripts/git/` provides explicit setup and verification commands.
- `.githooks/` calls the same shared checks at commit and push boundaries.
- `scripts/bootstrap.sh` installs repository-local settings and reports readiness.
- `scripts/doctor.sh` diagnoses the workstation and repository without changing it.
- `templates/` contains reusable collaboration artifacts.

All Git writes use `git config --local`. Scripts are portable Bash and avoid
destructive operations, package installation, and project-framework assumptions.

