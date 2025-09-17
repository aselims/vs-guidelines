# Venture Studio Guidelines

Global standards for all studio projects. This repository provides a single source of truth for our technology stack, coding rules, contribution process, deployment patterns, testing strategy, and runnable starter examples for new projects.

## Onboarding Checklist

Follow this checklist when starting a new project or joining an existing one:

1. Read `TECH-STACK.md` to understand our standard stack and usage patterns.
2. Read `AI-CODING-RULES.md` to align with our AI + human coding rules.
3. Clone from `EXAMPLES/` to bootstrap new projects (frontend and/or backend).
4. Follow `CONTRIBUTION.md` before committing or opening pull requests.

## What’s Inside

- `TECH-STACK.md`: Frontend, backend, and infra standards with example snippets.
- `AI-CODING-RULES.md`: Rules and guardrails for AI agents and humans.
- `CONTRIBUTION.md`: Branching, commits, and PR quality gates.
- `DEPLOYMENT.md`: Docker, Nginx, and SSL (Certbot) reference.
- `TESTING.md`: Unit, integration, and E2E testing strategy.
- `EXAMPLES/`: Minimal Next.js and NestJS + Prisma starters, plus `docker-compose.yml`.
- `.eslintrc.json`: Shared linting config for TypeScript + Prettier.

## Getting Started Quickly

- Frontend starter: `EXAMPLES/frontend-starter`
- Backend starter: `EXAMPLES/backend-starter`
- Orchestrate locally: `EXAMPLES/docker-compose.yml`

Or use the scaffold CLI to generate a new project with installs:

```bash
bash venture-studio-guidelines/scripts/scaffold.sh my-app
```

All TypeScript examples target Node.js 22+ and modern frameworks (Next.js 15+, NestJS 11+). Use these as references or as a base to scaffold new services.
