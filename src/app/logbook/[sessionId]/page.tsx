import { LogbookEntry } from "@/components/logbook/LogbookEntry";

export default async function SailEntryPage({ params }: { params: Promise<{ sessionId: string }> }) {
  const { sessionId } = await params;
  return <LogbookEntry sessionId={sessionId} />;
}
