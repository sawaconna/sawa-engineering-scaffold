# Contributing

## First-time project setup

Install Git, GitHub CLI, Node.js, and npm. Authenticate GitHub CLI as `sawaconna`.
pnpm, Docker, and the Vercel CLI are detected by the doctor but are optional.

To adopt a stable scaffold checkout into a SAWA repository:

```bash
./scripts/adopt.sh /path/to/sawaconna-project
cd /path/to/sawaconna-project
./scripts/bootstrap.sh
```

Review the adoption summary and commit `.sawa-scaffold-version` and
`.sawa-scaffold-manifest` with the installed assets.

## Updating a project

From a checkout of the newer scaffold release:

```bash
./scripts/update.sh /path/to/sawaconna-project
```

Review every `KEEP` result as a project customization. Resolve differences
deliberately; do not replace project-specific documentation or policy silently.
Then run bootstrap plus the consuming project's lint, type-check, tests, and build.

## Making scaffold changes

Create a branch using `feature/`, `bugfix/`, `hotfix/`, or `release/`. Use
Conventional Commits and keep each pull request focused. Update `VERSION` according
to semantic versioning, validate Bash syntax, hooks, adoption, update behavior, and
version detection, then test the change in a real SAWA repository before promotion.

Direct commits and pushes to `main` and `staging` are prohibited. Open a pull
request into `staging`, complete the template, and obtain review before merge.
