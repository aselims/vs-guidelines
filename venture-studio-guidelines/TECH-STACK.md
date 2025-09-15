# Tech Stack

Standard stack and patterns used across all projects.

## Frontend

- Framework: Next.js 15 (LTS, App Router)
- Language: TypeScript (strict)
- Styling: Tailwind CSS
- Data: TanStack Query (v5)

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
