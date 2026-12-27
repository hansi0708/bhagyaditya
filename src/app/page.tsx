const sections = [
  ["Kundli", "Make your birth chart from date, time and place."],
  ["Appointments", "Book a consultation with our astrologer."],
  ["Puja and pandits", "Find the right ritual and the samagri it needs."],
  ["Shop", "Gemstones, yantras and puja samagri."],
];

export default function Home() {
  return (
    <main>
      <section className="hero">
        <div>
          <h1>भाग्यादित्य<br />Bhagyaditya</h1>
          <p>Your kundli, your astrologer and your puja, in one place.</p>
        </div>
        {/* North Indian kundli chart frame */}
        <svg viewBox="0 0 200 200" role="img" aria-label="Kundli chart outline">
          <path d="M2 2H198V198H2Z M2 2L198 198 M198 2L2 198 M100 2L198 100L100 198L2 100Z" />
        </svg>
      </section>
      <ul>
        {sections.map(([name, text]) => (
          <li key={name}>
            <h2>{name}</h2>
            <p>{text}</p>
            <small>Coming soon</small>
          </li>
        ))}
      </ul>
    </main>
  );
}