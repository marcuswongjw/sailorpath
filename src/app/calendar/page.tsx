import { Suspense } from "react";
import { Metadata } from "next";
import { DbOffline } from "@/components/DbOffline";
import { RegattaCalendarClient } from "@/components/calendar/RegattaCalendarClient";
import { getPublicCalendarData } from "@/lib/calendar/publicCalendar";
import { PENDING_REGATTAS } from "@/lib/calendar/pendingRegattas";

export const revalidate = 3600;

export const metadata: Metadata = {
  title: "Regattas and results | SailorPath",
  description:
    "Find Singapore and international sailing regattas, dates, venues, and available Notices of Race and registration links.",
};

export default async function CalendarPage() {
  let calendar;
  try {
    calendar = await getPublicCalendarData();
  } catch {
    return <DbOffline title="Calendar is temporarily unavailable" />;
  }
  const { allRegattas, resultSheetsByEvent } = calendar;

  return (
    <Suspense fallback={null}>
      <RegattaCalendarClient
        regattas={allRegattas}
        pendingRegattas={PENDING_REGATTAS}
        resultSheetsByEvent={resultSheetsByEvent}
      />
    </Suspense>
  );
}
