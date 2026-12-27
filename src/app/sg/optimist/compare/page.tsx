import { Suspense } from "react";
import { CompareSailorsView } from "@/components/CompareSailorsView";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Compare Optimist sailors | SailorPath",
  description: "Compare two sailors across Singapore Optimist ranking regattas.",
};

export const revalidate = 3600;

export default function ComparePage() {
  return (
    <Suspense fallback={null}>
      <CompareSailorsView />
    </Suspense>
  );
}
