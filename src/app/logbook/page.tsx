import { LogbookList } from "@/components/logbook/LogbookList";

export default async function LogbookPage({ searchParams }: { searchParams: Promise<{ saved?: string }> }) {
  const { saved } = await searchParams;
  const savedId = typeof saved === "string" && /^[a-zA-Z0-9-]+$/.test(saved) ? saved : undefined;
  return <LogbookList savedId={savedId} />;
}
