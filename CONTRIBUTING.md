# Contributing

## First-time setup

Install Git, GitHub CLI, Node.js, npm, and pnpm. Authenticate GitHub CLI as the
`sawaconna` account, clone the repository, and run:

```bash
./scripts/bootstrap.sh
```

Bootstrap sets only repository-local Git identity and hooks. It is safe to run
again. Use `./scripts/doctor.sh` for a complete diagnostic report.

## Make a change

Create a branch with an approved prefix:

```bash
git switch -c feature/short-description
```

Valid prefixes are `feature/`, `bugfix/`, `hotfix/`, and `release/`. Commits and
pushes directly on `main` or `staging` are blocked.

Commit one logical change at a time using Conventional Commits, for example:

```bash
git commit -m "feat: add project health endpoint"
```

Before pushing, run the repository's documented lint, type-check, test, and build
commands. Push your branch, open a pull request, complete the template, and request
review. See `PROJECT_RULES.md` for the complete policy.

