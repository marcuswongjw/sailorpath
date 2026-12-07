import { deliverSupportEmail } from "@/lib/supportDelivery";
import { NextResponse } from "next/server";
import { withUserChangeTracking } from "@/lib/userChanges";
import { desc, eq, inArray } from "drizzle-orm";
import { getAuthContext, jsonError, requireSuperadmin } from "@/lib/auth";
import { db, withDatabaseRetry } from "@/db";
import { supportDeliveries, supportMessages } from "@/db/schema";
import { trackUsage } from "@/lib/usage";
import {
  clientIpFromRequest,
  rateLimitAsync,
  rateLimitResponse,
} from "@/lib/rateLimit";
import { asBoundedText, asEmail, asHttpUrl, asString, asUuid, parseJsonRecord } from "@/lib/validate";

export const maxDuration = 60;

const TOPICS = new Set([
  "account",
  "claim",
  "ranking",
  "profile",
  "bug",
  "waitlist",
  "other",
]);
const SUPPORT_STATUSES = ["new", "read", "resolved"] as const;
type SupportStatus = (typeof SUPPORT_STATUSES)[number];

function isSupportStatus(value: string): value is SupportStatus {
  return SUPPORT_STATUSES.some((status) => status === value);
}

/** Public: submit a support message */
async function handlePOST(req: Request) {
  try {
    const ip = clientIpFromRequest(req);
    const rl = await rateLimitAsync(`support:${ip}`, 5, 15 * 60 * 1000);
    if (!rl.ok) return rateLimitResponse(rl.retryAfterSec);

    const parsedBody = await parseJsonRecord(req);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const emailR = asEmail(body.email);
    if (!emailR.ok) {
      return NextResponse.json({ error: emailR.error }, { status: 400 });
    }
    const messageR = asBoundedText(body.body ?? body.message, {
      min: 10,
      max: 4000,
      field: "message",
      required: true,
    });
    if (!messageR.ok || !messageR.value) {
      return NextResponse.json(
        { error: messageR.ok ? "Message required" : messageR.error },
        { status: 400 }
      );
    }
    const name = asString(body.name, 120);
    const topicRaw = String(body.topic || "other").toLowerCase();
    const topic = TOPICS.has(topicRaw) ? topicRaw : "other";
    const pageUrlR = asHttpUrl(body.pageUrl, "pageUrl", 500);
    if (!pageUrlR.ok) {
      return NextResponse.json({ error: pageUrlR.error }, { status: 400 });
    }
    const email = emailR.value;
    const message = messageR.value;
    const pageUrl = pageUrlR.value;

    let userId: string | null = null;
    try {
      const auth = await getAuthContext();
      userId = auth?.userId ?? null;
    } catch {
      /* optional */
    }

    const [row] = await db
      .insert(supportMessages)
      .values({
        userId,
        email,
        name: name || null,
        topic,
        body: message,
        pageUrl,
        status: "new",
      })
      .returning({ id: supportMessages.id });

    void trackUsage({
      eventType: topic === "waitlist" ? "waitlist_submit" : "support_submit",
      path: topic === "waitlist" ? "/" : "/support",
      meta: {
        topic,
        // WaitlistForm sends role in `name` field (privacy: role only, not free text)
        role:
          topic === "waitlist" && name
            ? name.toLowerCase().slice(0, 40)
            : null,
      },
    });

    let acknowledgementStatus = "failed";
    try {
      acknowledgementStatus = (await deliverSupportEmail({ messageId: row.id, id: row.id, kind: "acknowledgement" })).status;
    } catch { console.warn("[support] Acknowledgement failed; support request remains saved."); }

    return NextResponse.json({
      ok: true,
      id: row.id,
      acknowledgementStatus,
      message: acknowledgementStatus === "sent" ? "Your request is saved. A confirmation email has been sent." : "Your request is saved, but we could not send the confirmation email. You do not need to submit it again.",
    });
  } catch (e) {
    console.error("support POST", e);
    return jsonError(e);
  }
}

export const POST = withUserChangeTracking("support", handlePOST);

/** Superadmin: list support messages */
export async function GET(req: Request) {
  try {
    await requireSuperadmin();
    const { searchParams } = new URL(req.url);
    const statusParam = searchParams.get("status");
    if (statusParam !== null && !isSupportStatus(statusParam)) {
      return NextResponse.json(
        { error: "status must be new, read, or resolved" },
        { status: 400 }
      );
    }
    const status = statusParam as SupportStatus | null;
    const requestedLimit = Number(searchParams.get("limit"));
    const limit =
      Number.isInteger(requestedLimit) && requestedLimit > 0
        ? Math.min(requestedLimit, 100)
        : 100;

    const rows = await withDatabaseRetry(
      () =>
        status
          ? db
              .select()
              .from(supportMessages)
              .where(eq(supportMessages.status, status))
              .orderBy(desc(supportMessages.createdAt))
              .limit(limit)
          : db
              .select()
              .from(supportMessages)
              .orderBy(desc(supportMessages.createdAt))
              .limit(limit),
      { label: "admin.support.get" }
    );

    const deliveries = rows.length ? await withDatabaseRetry(() => db.select().from(supportDeliveries)
      .where(inArray(supportDeliveries.messageId, rows.map((row) => row.id))).orderBy(desc(supportDeliveries.createdAt)), { label: "admin.support.deliveries" }) : [];
    return NextResponse.json({ messages: rows.map((row) => ({ ...row, deliveries: deliveries.filter((delivery) => delivery.messageId === row.id) })) }, { headers: { "Cache-Control": "private, no-store" } });
  } catch (e) {
    return jsonError(e);
  }
}

/** Superadmin: update status */
export async function PATCH(req: Request) {
  try {
    await requireSuperadmin();
    const parsedBody = await parseJsonRecord(req);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const idR = asUuid(body.id, "id");
    const status = String(body.status || "").trim();
    if (!idR.ok || !["new", "read", "resolved"].includes(status)) {
      return NextResponse.json(
        { error: "id and status (new|read|resolved) required" },
        { status: 400 }
      );
    }
    const id = idR.value;
    const [updated] = await db
      .update(supportMessages)
      .set({
        status: status as "new" | "read" | "resolved",
        updatedAt: new Date(),
      })
      .where(eq(supportMessages.id, id))
      .returning();
    if (!updated) {
      return NextResponse.json({ error: "Not found" }, { status: 404 });
    }
    return NextResponse.json({ ok: true, message: updated });
  } catch (e) {
    return jsonError(e);
  }
}
