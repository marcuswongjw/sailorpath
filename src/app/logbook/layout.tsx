import type { Metadata } from "next";
import type { ReactNode } from "react";

export const metadata: Metadata = {
  title: "My private logbook | SailorPath",
  description: "Your private sailing reflections and next actions.",
  robots: { index: false, follow: false, nocache: true, googleBot: { index: false, follow: false, noimageindex: true } },
};

export default function LogbookLayout({ children }: { children: ReactNode }) {
  return children;
}
