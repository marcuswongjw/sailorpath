/**
 * Which screen sent the visitor to /login, derived from the `next` target.
 * Pure helpers only: no IO, no request context.
 */
export type LoginContext =
  | { kind: "claim"; handle: string }
  | { kind: "selection"; classLabel: string }
  | { kind: "squad" }
  | { kind: "logbook" }
  | { kind: "following" }
  | { kind: "generic" };

export type LoginContextCopy = {
  eyebrow: string | null;
  heading: string;
  subline: string | null;
};

const CLASS_LABELS: Record<string, string> = {
  optimist: "Optimist",
  ilca4: "ILCA 4",
  ilca6: "ILCA 6",
  ilca7: "ILCA 7",
  laser: "Laser",
  "29er": "29er",
  "420": "420",
  "49er": "49er",
  "49erfx": "49erFX",
  "470": "470",
  x15: "X-15",
  techno293: "Techno 293",
  windsurf: "Windsurf",
  iqfoil: "iQFOiL",
  wingfoil: "Wingfoil",
};

function classLabel(segment: string): string {
  const key = segment.toLowerCase();
  if (CLASS_LABELS[key]) return CLASS_LABELS[key];
  return key.charAt(0).toUpperCase() + key.slice(1);
}

function safeSegments(pathname: string): string[] {
  return pathname
    .split("/")
    .filter(Boolean)
    .map((segment) => {
      try {
        return decodeURIComponent(segment).toLowerCase();
      } catch {
        return segment.toLowerCase();
      }
    });
}

export function resolveLoginContext(nextPath: string, origin: string): LoginContext {
  let url: URL;
  let originUrl: URL;
  try {
    url = new URL(nextPath || "/", origin);
    originUrl = new URL(origin);
  } catch {
    return { kind: "generic" };
  }
  if (url.origin !== originUrl.origin) return { kind: "generic" };

  const [first, second, third] = safeSegments(url.pathname);
  if (first === "sailors" && second && url.searchParams.get("claim") === "1") {
    return { kind: "claim", handle: second };
  }
  if (first === "sg" && second && third === "selection") {
    return { kind: "selection", classLabel: classLabel(second) };
  }
  if (first === "sg" && second && (third === "gold" || (!third && second !== "selection"))) {
    return { kind: "squad" };
  }
  if (first === "logbook") return { kind: "logbook" };
  if (first === "following") return { kind: "following" };
  return { kind: "generic" };
}

export function loginContextCopy(
  context: LoginContext,
  options: { claimName?: string | null; googleEnabled?: boolean } = {}
): LoginContextCopy {
  switch (context.kind) {
    case "claim": {
      const name = options.claimName?.trim();
      return {
        eyebrow: "Profile claim",
        heading: name ? `Claim ${name}'s profile` : "Claim your sailor profile",
        subline: name
          ? "Sign in or create an account to request access. We review requests before granting access, then you can edit this profile."
          : "Sign in or create an account to submit a claim.",
      };
    }
    case "selection":
      return {
        eyebrow: "Selection trials",
        heading: "See the projected National Squad & Selection Trials",
        subline: `This ${context.classLabel} leaderboard is available to signed-in accounts.`,
      };
    case "squad":
      return {
        eyebrow: "Rankings",
        heading: "Sign in to see squad status",
        subline:
          "Projected National Squad and Selection Trials status is shown to signed-in accounts. Rankings browsing stays free.",
      };
    case "logbook":
      return {
        eyebrow: "Private logbook",
        heading: "Open your private logbook",
        subline: "Your logbook belongs to your account and needs no profile claim.",
      };
    case "following":
      return {
        eyebrow: "Following",
        heading: "Keep up with the sailors you follow",
        subline: "Followed sailors and their new results are saved to your account.",
      };
    default:
      return {
        eyebrow: null,
        heading: "Log in or sign up",
        subline: options.googleEnabled === false ? null : "Continue with Google to get started.",
      };
  }
}

/** "SGP 3026 · Constant Wind SeaSports"; empty parts are dropped. */
export function claimCardMeta(input: {
  nationality?: string | null;
  sailNumber?: string | null;
  club?: string | null;
}): string {
  const code = input.nationality?.trim().toUpperCase();
  const sail = input.sailNumber?.trim();
  const nation = code === "SG" ? "SGP" : code || "";
  const sailLine = [nation, sail].filter(Boolean).join(" ");
  return [sailLine, input.club?.trim()].filter(Boolean).join(" · ");
}
