# SAWA Engineering Scaffold

The official, versioned engineering foundation for repositories owned by
[`sawaconna`](https://github.com/sawaconna). It standardizes repository-local Git
identity, branch and remote policy, commit messages, hooks, diagnostics, and
collaboration documentation. It intentionally supports only the `sawaconna` owner.

Current version: **1.1.0** (see `VERSION`).

## Structure

```text
.
├── .githooks/                  # commit and push policy enforcement
├── scripts/
│   ├── adopt.sh                # first-time safe installation
│   ├── update.sh               # version-aware synchronization
│   ├── bootstrap.sh            # local setup plus doctor
│   ├── doctor.sh               # workstation and repository diagnostics
│   ├── git/                    # Git setup and verification
│   └── lib/                    # shared policy and synchronization logic
├── templates/                  # reusable collaboration assets
├── CONTRIBUTING.md
├── PROJECT_RULES.md
├── VERSION
└── scaffold.config             # single source of repository policy values
```

## Adopt the scaffold

Clone or check out the desired stable scaffold version, then run from this scaffold
checkout:

```bash
./scripts/adopt.sh /path/to/sawaconna-project
```

Adoption verifies the target Git repository, installs supported assets, merges
known `.gitignore` and `.gitattributes` entries, configures repository-local Git,
and records `.sawa-scaffold-version` plus `.sawa-scaffold-manifest`. Existing
project files that are not a known unmodified scaffold baseline are preserved.
Review the summary, commit the installed metadata, and run:

```bash
cd /path/to/sawaconna-project
./scripts/bootstrap.sh
```

Bootstrap is idempotent. It verifies required tools, installs hooks, configures only
local Git values, and executes the doctor.

## Update an adopted repository

Check out the newer scaffold version and run:

```bash
./scripts/update.sh /path/to/sawaconna-project
```

The updater detects the installed version, compares managed file hashes, reports
outdated assets, and synchronizes only unmodified scaffold-managed files. New
assets are installed; project customizations are reported as `KEEP` and never
silently overwritten. Known v1.0 files are recognized even without a manifest.

## Versioning and lifecycle

The scaffold follows semantic versioning:

- Patch: backward-compatible fixes.
- Minor: backward-compatible capabilities or policy improvements.
- Major: changes requiring consumer migration.

Lifecycle: develop and validate on a feature branch, review into `staging`, test on
a real SAWA project, promote to `main`, and publish a version tag. Consumers adopt
or update from a stable branch or tag, review preserved customizations, run
bootstrap and project checks, then merge through their normal pull-request flow.

Read `PROJECT_RULES.md` for policy, `CONTRIBUTING.md` for contributor workflow, and
`docs/ARCHITECTURE.md` for implementation details.
