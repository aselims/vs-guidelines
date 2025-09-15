export const metadata = {
  title: "Frontend Starter",
  description: "Minimal Next.js starter with TanStack Query",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}

