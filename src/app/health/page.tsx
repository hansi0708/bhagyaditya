export default async function HealthPage() {
  const response = await fetch(`${process.env.NEXT_PUBLIC_SUPABASE_URL}/auth/v1/settings`, {
    headers: { apikey: process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY! },
    cache: "no-store",
  });

  return (
    <main className="page">
      <h1>{response.ok ? "Supabase connected" : `Connection failed (${response.status})`}</h1>
    </main>
  );
}