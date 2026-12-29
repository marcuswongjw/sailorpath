import Link from "next/link";
import { ExternalLink } from "lucide-react";

type FooterLink = {
  href: string;
  label: string;
  external?: boolean;
};

export function ClassHubFooter({
  links = [],
}: {
  links?: readonly FooterLink[];
}) {
  return (
    <footer className="flex flex-wrap items-center gap-x-5 gap-y-2 border-t border-cool-veil pt-6 text-sm">
      {links.map((item) =>
        item.external ? (
          <a
            key={item.href}
            href={item.href}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex min-h-10 items-center gap-1.5 font-semibold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-offset-4"
          >
            <span>{item.label}</span>
            <ExternalLink aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
          </a>
        ) : (
          <Link
            key={item.href}
            href={item.href}
            className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-offset-4"
          >
            {item.label}
          </Link>
        ),
      )}
      <Link
        href="/classes"
        className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-offset-4"
      >
        Explore all classes
      </Link>
      <Link
        href="/support"
        className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-offset-4"
      >
        Suggest a correction
      </Link>
    </footer>
  );
}
