"use client";
import { QueryClient, QueryClientProvider, useQuery } from "@tanstack/react-query";
import React from "react";

function fetchGreeting(): Promise<{ message: string }> {
  return fetch("/api/hello", { cache: "no-store" }).then((r) => r.json());
}

function Greeting() {
  const { data, isLoading, error } = useQuery({ queryKey: ["greeting"], queryFn: fetchGreeting });
  if (isLoading) return <p>Loading…</p>;
  if (error) return <p>Failed to load</p>;
  return <h1>{data?.message}</h1>;
}

export default function Page() {
  const [client] = React.useState(() => new QueryClient());
  return (
    <QueryClientProvider client={client}>
      <Greeting />
    </QueryClientProvider>
  );
}

