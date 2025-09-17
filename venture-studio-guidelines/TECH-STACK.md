# Tech Stack

Standard stack and patterns used across all projects.

## Frontend

- Framework: Next.js 15 (LTS, App Router)
- Language: TypeScript (strict)
- Styling: Tailwind CSS
- Data: TanStack Query (v5)
- Icons: Lucide (`lucide-react`)
- Forms/validation (recommended): React Hook Form + Zod

### Project Scaffold CLI

Use the built-in CLI to scaffold a new project with the starters and install base dependencies.

Commands

```bash
# Both frontend and backend into ./my-app
bash venture-studio-guidelines/scripts/scaffold.sh my-app

# Only frontend
bash venture-studio-guidelines/scripts/scaffold.sh my-web --frontend

# Only backend, skip installs
bash venture-studio-guidelines/scripts/scaffold.sh my-api --backend --no-install

# Force package manager (npm|pnpm|yarn|bun)
bash venture-studio-guidelines/scripts/scaffold.sh my-app --pkg-manager pnpm
```

What it does
- Copies `EXAMPLES/frontend-starter` to `./<project>/frontend` and `EXAMPLES/backend-starter` to `./<project>/backend`.
- Optionally installs deps using your package manager and runs `prisma generate`.
- If both are created, writes a `docker-compose.yml` to run db, backend, and frontend together.

### Framework CLIs (Alternative)

You can also scaffold new apps directly with the official CLIs and then add our base dependencies.

Next.js (Frontend)

```bash
# 1) Create Next.js 15 app with TS, App Router, Tailwind, ESLint
npx create-next-app@latest my-web \
  --ts --app --eslint --tailwind --use-npm

cd my-web

# 2) Install base deps
npm i @tanstack/react-query lucide-react react-hook-form zod

# 3) Add React Query provider (example)
# app/providers.tsx
cat > app/providers.tsx <<'TSX'
"use client";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import React from "react";

export default function Providers({ children }: { children: React.ReactNode }) {
  const [client] = React.useState(() => new QueryClient());
  return <QueryClientProvider client={client}>{children}</QueryClientProvider>;
}
TSX

# 4) Wrap the layout (edit app/layout.tsx)
# Add: import Providers from "./providers" and wrap <body>{children}</body>

# 5) Optional: Add an icon usage (Lucide)
# In any client component: import { CheckCircle } from "lucide-react";
```

NestJS (Backend)

```bash
# 1) Create NestJS 11 project
npx @nestjs/cli new my-api --package-manager npm
cd my-api

# 2) Validation + Prisma
npm i class-validator class-transformer @prisma/client
npm i -D prisma
npx prisma init --datasource-provider postgresql

# 3) Enable global validation (src/main.ts)
cat > src/main.ts <<'TS'
import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { ValidationPipe } from "@nestjs/common";
import { AppModule } from "./app.module";

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true }));
  await app.listen(process.env.PORT ? Number(process.env.PORT) : 4000);
}
bootstrap();
TS

# 4) Define a simple User model and migrate
cat > prisma/schema.prisma <<'PRISMA'
generator client {
  provider = "prisma-client-js"
}
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
model User {
  id        Int      @id @default(autoincrement())
  email     String   @unique
  name      String?
  createdAt DateTime @default(now())
}
PRISMA

npx prisma migrate dev --name init

# 5) Optional: OpenAPI (Swagger)
npm i @nestjs/swagger swagger-ui-express
# Add in main.ts:
#   import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
#   const config = new DocumentBuilder().setTitle('API').setVersion('1.0').build();
#   const doc = SwaggerModule.createDocument(app, config);
#   SwaggerModule.setup('docs', app, doc);
```

### Frontend Example

Example: Client component using TanStack Query

```tsx
// app/page.tsx (excerpt)
"use client";
import { useQuery } from "@tanstack/react-query";

function fetchGreeting(): Promise<{ message: string }> {
  return fetch("/api/hello").then((r) => r.json());
}

export default function Page() {
  const { data, isLoading, error } = useQuery({
    queryKey: ["greeting"],
    queryFn: fetchGreeting,
  });

  if (isLoading) return <p>Loading…</p>;
  if (error) return <p>Something went wrong</p>;
  return <h1>{data?.message}</h1>;
}
```

Example: Using a Lucide icon in a client component

```tsx
"use client";
import { CheckCircle } from "lucide-react";

export default function SuccessMessage({ text }: { text: string }) {
  return (
    <div className="flex items-center gap-2 text-green-600">
      <CheckCircle aria-hidden size={18} />
      <span>{text}</span>
    </div>
  );
}
```

## Backend

- Framework: NestJS 11 (LTS)
- ORM: Prisma 6
- Database: PostgreSQL 16+

Example: NestJS controller

```ts
import { Controller, Get, Post, Body } from "@nestjs/common";
import { UsersService } from "./users.service";
import { CreateUserDto } from "./dto/create-user.dto";

@Controller("users")
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get()
  findAll() {
    return this.users.findAll();
  }

  @Post()
  create(@Body() dto: CreateUserDto) {
    return this.users.create(dto);
  }
}
```

Example: Prisma schema

```prisma
// prisma/schema.prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id        Int      @id @default(autoincrement())
  email     String   @unique
  name      String?
  createdAt DateTime @default(now())
}
```

## Infrastructure

- Containers: Docker
- Reverse proxy: Nginx
- TLS: Certbot (Let’s Encrypt)

Example: Backend Dockerfile (Node.js 22 LTS Alpine)

```dockerfile
FROM node:22-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev=false

FROM node:22-alpine AS build
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npx prisma generate && npm run build

FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production
RUN addgroup -S nodejs && adduser -S node -G nodejs
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/prisma ./prisma
USER node
EXPOSE 4000
CMD ["node", "dist/main.js"]
```
