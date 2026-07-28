# SAWA project rules

These rules apply to repositories owned by the GitHub account `sawaconna`.

Policy values are defined once in `scaffold.config`. Scripts and hooks must read
that file rather than duplicate owner, identity, or protected-branch values.

## Git identity

Every repository must use repository-local configuration:

```text
user.name=sawaconna
user.email=272662102+sawaconna@users.noreply.github.com
```

Never change global Git configuration as part of project setup.

## Git workflow and branches

Start work from an up-to-date protected branch and create a focused branch using
one of these prefixes: `feature/`, `bugfix/`, `hotfix/`, or `release/`.
Direct commits and pushes to `main` and `staging` are prohibited. Keep each branch
limited to one logical change and remove it after merge.

## Commits

Use Conventional Commits:

```text
<type>(optional-scope): <description>
```

Allowed types are `feat`, `fix`, `docs`, `build`, `ci`, `style`, `perf`, `test`,
`refactor`, and `chore`. Write imperative, specific descriptions.

## Pull requests

Push the working branch and open a pull request into the intended protected branch.
Complete the pull request template, keep the diff focused, run project checks, and
obtain the required review before merge. Do not bypass branch protection.

## Repository conventions

- The `origin` remote must be a repository under `github.com/sawaconna/`.
- GitHub CLI must be authenticated as `sawaconna`.
- Secrets belong in managed environment variables, never in Git.
- Document required environment variables in `.env.example` without real values.
- Prefer idempotent automation and pin runtime/tool versions where the project supports it.
- Add framework-specific lint, type-check, test, and build commands to the project README.

## Vercel workflow

Connect only the matching `sawaconna` GitHub repository to its Vercel project.
Use preview deployments to validate pull requests. Store secrets separately for
Preview and Production, promote only reviewed changes, and verify the production
deployment after merge. Never commit `.vercel/` or credentials.

## Scaffold lifecycle

- Record the installed release in `.sawa-scaffold-version` and managed hashes in
  `.sawa-scaffold-manifest`; commit both files in consuming repositories.
- Adopt or update from a reviewed stable branch or semantic version tag.
- Use `scripts/update.sh` to synchronize managed assets. Never overwrite a file
  reported as project-customized without explicit review.
- Run `scripts/bootstrap.sh` and all project quality checks after every update.
- Validate scaffold changes in a real SAWA project before promoting them to `main`.

