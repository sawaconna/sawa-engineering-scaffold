# SAWA Engineering Scaffold

The official engineering foundation for software repositories owned by
[`sawaconna`](https://github.com/sawaconna). It standardizes local Git identity,
branch and remote policy, commit messages, hooks, workstation diagnostics, and
collaboration documentation across current and future SAWA projects.

This scaffold intentionally supports only the `sawaconna` GitHub owner.

## Structure

```text
.
├── .githooks/
│   ├── commit-msg
│   ├── pre-commit
│   └── pre-push
├── docs/
│   └── ARCHITECTURE.md
├── scripts/
│   ├── bootstrap.sh
│   ├── doctor.sh
│   ├── git/
│   │   ├── setup-git.sh
│   │   └── verify-git.sh
│   └── lib/
│       └── common.sh
├── templates/
│   ├── README.md
│   └── pull_request_template.md
├── CONTRIBUTING.md
├── PROJECT_RULES.md
└── README.md
```

## Bootstrap

From the repository root in Linux or WSL:

```bash
./scripts/bootstrap.sh
```

The command checks required tooling, writes the required identity with
`git config --local`, enables `.githooks`, and runs policy verification. It never
changes global Git configuration and is idempotent.

To inspect a workstation and repository without changing configuration:

```bash
./scripts/doctor.sh
```

To verify only Git and GitHub policy:

```bash
./scripts/git/verify-git.sh
```

## Reuse in a future repository

1. Copy `.githooks/`, `scripts/`, `templates/`, `PROJECT_RULES.md`, and
   `CONTRIBUTING.md` into the new `sawaconna` repository.
2. Merge the scaffold `.gitignore` entries with project-specific entries.
3. Copy `templates/pull_request_template.md` to
   `.github/pull_request_template.md` when pull request templating is desired.
4. Add the project's runtime, test, build, and deployment details to its README.
5. Run `./scripts/bootstrap.sh` and resolve every failed check before development.

The shared shell library is the policy source of truth. When the organization
changes a rule, update the scaffold, test it here, and deliberately propagate the
versioned change to each consuming repository.

## Policies

Read [PROJECT_RULES.md](PROJECT_RULES.md) for development and deployment rules and
[CONTRIBUTING.md](CONTRIBUTING.md) for the contributor workflow. Implementation
details are documented in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
