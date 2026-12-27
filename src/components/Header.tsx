"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";

const links = [
  ["/kundli", "Kundli"],
  ["/appointments", "Appointments"],
  ["/puja", "Puja and pandits"],
  ["/shop", "Shop"],
  ["/articles", "Articles"],
];

export default function Header() {
  const path = usePathname();

  return (
    <header className="header">
      <Link href="/" className="brand">भाग्यादित्य</Link>
      <nav aria-label="Main">
        {links.map(([href, label]) => (
          <Link key={href} href={href} aria-current={path === href ? "page" : undefined}>
            {label}
          </Link>
        ))}
      </nav>
    </header>
  );
}