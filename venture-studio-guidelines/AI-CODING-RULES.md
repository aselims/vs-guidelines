# AI Coding Rules

Rules for AI agents and humans collaborating on code in this studio.

## TypeScript

- Always enable `strict` mode in `tsconfig.json`.
- Prefer explicit types for public APIs. Infer internally where clear.
- No `any` unless justified with a short comment.

## Types, DTOs, and Contracts

- Use existing types and DTOs; do not redefine overlapping shapes.
- For NestJS, define DTOs with `class-validator` and `class-transformer`.
- Keep server-client contracts in sync via OpenAPI (REST-first).

## Data Access and Fetching

- Frontend data fetching: TanStack Query (v5). No ad-hoc `fetch` in components without cache/invalidations.
- Backend database access: Prisma only. No raw SQL unless necessary, and then via `prisma.$queryRaw` with parameterization.

## API Design

- Default: REST APIs documented with OpenAPI/Swagger.
- Use resource-oriented routes and proper HTTP status codes.
- Validation at the edge (DTOs + pipes). Do not accept unvalidated input.

## Quality Gates

- Lint: ESLint with `@typescript-eslint` + Prettier. No warnings in CI.
- Formatting: Prettier enforced; no mixed styles.
- Tests: At least one unit test per feature. Include minimal integration tests for critical paths.

## Project Hygiene

- Consistent error handling. Do not leak internal errors to clients.
- Feature flags behind environment variables where applicable.
- Avoid duplicated logic. Extract shared utilities.

## Security

- Never commit secrets. Use `.env` files and secret managers.
- Validate and sanitize all external inputs.
- Use parameterized queries with Prisma. Avoid string concatenation in queries.

## Performance

- Use TanStack Query cache keys and stale times appropriately.
- Use Prisma `select`/`include` minimally to fetch only required fields.
- Use pagination for list endpoints. Avoid returning unbounded arrays.

