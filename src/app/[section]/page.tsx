import { notFound } from "next/navigation";

const titles: Record<string, string> = {
  kundli: "Kundli",
  appointments: "Appointments",
  puja: "Puja and pandits",
  shop: "Shop",
  articles: "Articles",
};

export default async function SectionPage({ params }: { params: Promise<{ section: string }> }) {
  const { section } = await params;
  if (!Object.hasOwn(titles, section)) notFound();

  return (
    <main className="page">
      <h1>{titles[section]}</h1>
      <p>This section is coming soon.</p>
    </main>
  );
}