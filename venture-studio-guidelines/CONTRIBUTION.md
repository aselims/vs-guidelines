# Contribution Guidelines

## Branching

- Features: `feature/<short-kebab-summary>`
- Bug fixes: `bugfix/<issue-or-summary>`
- Hot fixes: `hotfix/<critical-fix>`

Examples:

- `feature/user-profile-edit`
- `bugfix/login-rate-limit`
- `hotfix/rollback-broken-migration`

## Conventional Commits

Use the following types:

- `feat:` new feature
- `fix:` bug fix
- `docs:` documentation changes
- `refactor:` code refactoring without behavior changes
- `test:` add or update tests
- `chore:` tooling, ci, deps updates

Examples:

- `feat(users): add update endpoint`
- `fix(auth): handle expired refresh token`
- `docs(readme): add setup steps`

## Pull Requests

- All PRs must pass lint and tests.
- Include a brief description, screenshots/logs if relevant.
- Keep PRs scoped and reviewable. Split large changes.
- Update docs when changing public behavior or patterns.

