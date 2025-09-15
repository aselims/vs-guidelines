# Testing Strategy

Minimum expectations and examples for backend, frontend, and E2E.

## Backend (Jest + Supertest)

- Test levels: unit for services/pipes, integration for controllers with HTTP.
- Use `@nestjs/testing` utilities and `supertest` for HTTP assertions.

Example integration test:

```ts
import { Test } from "@nestjs/testing";
import { INestApplication } from "@nestjs/common";
import * as request from "supertest";
import { AppModule } from "../src/app.module";

describe("Users (e2e)", () => {
  let app: INestApplication;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication();
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it("GET /users", async () => {
    await request(app.getHttpServer()).get("/users").expect(200);
  });
});
```

## Frontend (React Testing Library)

- Test UI behavior rather than implementation details.
- Prefer queries like `getByRole`, `getByText`.

Example:

```tsx
import { render, screen } from "@testing-library/react";
import Home from "../app/page";

it("renders loading initially", () => {
  render(<Home />);
  expect(screen.getByText(/loading/i)).toBeInTheDocument();
});
```

## E2E (Playwright)

- Smoke test critical flows: sign-in, primary action, error path.
- Use CI to run headless on each PR.

Example Playwright test:

```ts
import { test, expect } from "@playwright/test";

test("home page loads", async ({ page }) => {
  await page.goto("http://localhost:3000");
  await expect(page.getByRole("heading")).toBeVisible();
});
```

## Policy

- Every feature must include at least one test.
- PRs must pass all tests and lints before merge.

