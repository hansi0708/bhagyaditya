import type { Metadata } from "next";
import { Mukta, Tiro_Devanagari_Hindi } from "next/font/google";
import "./globals.css";

import Header from "@/components/Header";
import Footer from "@/components/Footer";

const body = Mukta({ subsets: ["latin", "devanagari"], weight: ["400", "600"], variable: "--font-body" });
const head = Tiro_Devanagari_Hindi({ subsets: ["latin", "devanagari"], weight: "400", variable: "--font-head" });

export const metadata: Metadata = {
  title: "Bhagyaditya",
  description: "Kundli, astrologer appointments, puja services and samagri.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${body.variable} ${head.variable}`}>
      <body>
        <Header />
        <div className="content">{children}</div>
        <Footer />
      </body>
    </html>
  );
}