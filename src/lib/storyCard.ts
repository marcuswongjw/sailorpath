/**
 * Generates a 1080x1920 (9:16) Story Card PNG for Instagram, WhatsApp, and LINE Stories.
 * Pure client-side Canvas rendering with zero server round-trips.
 */
export type StoryCardInput = {
  name: string;
  handle: string;
  sailNumber?: string | null;
  club?: string | null;
  nationality?: string | null;
  highlightLabel?: string | null;
  highlightDetail?: string | null;
  medals?: { gold: number; silver: number; bronze: number };
};

export async function generateSailorStoryCardBlob(input: StoryCardInput): Promise<Blob | null> {
  if (typeof document === "undefined") return null;
  const canvas = document.createElement("canvas");
  canvas.width = 1080;
  canvas.height = 1920;
  const ctx = canvas.getContext("2d");
  if (!ctx) return null;

  // Harbour teal gradient background
  const grad = ctx.createLinearGradient(0, 0, 0, 1920);
  grad.addColorStop(0, "#0A5557");
  grad.addColorStop(0.6, "#083D3F");
  grad.addColorStop(1, "#052729");
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, 1080, 1920);

  // Subtle decorative racing stripe
  ctx.fillStyle = "#EA580C";
  ctx.fillRect(88, 160, 110, 12);

  // Brand wordmark
  ctx.fillStyle = "#F8F7F4";
  ctx.font = "bold 46px system-ui, -apple-system, sans-serif";
  ctx.fillText("SailorPath", 88, 130);

  // Sailor card container
  ctx.fillStyle = "#FAF9F6";
  ctx.beginPath();
  ctx.roundRect(72, 300, 936, 1260, 48);
  ctx.fill();

  // Country & sail number pill
  const metaParts = [input.nationality, input.sailNumber].filter(Boolean).join(" · ");
  if (metaParts) {
    ctx.fillStyle = "#E6F4F4";
    ctx.beginPath();
    ctx.roundRect(136, 380, Math.min(780, metaParts.length * 24 + 72), 68, 34);
    ctx.fill();
    ctx.fillStyle = "#0A5557";
    ctx.font = "bold 32px system-ui, -apple-system, sans-serif";
    ctx.fillText(metaParts, 172, 425);
  }

  // Sailor name (wrapped if long)
  ctx.fillStyle = "#073436";
  ctx.font = "800 76px system-ui, -apple-system, sans-serif";
  const words = input.name.split(/\s+/);
  let line = "";
  let y = 560;
  for (const w of words) {
    const test = line ? `${line} ${w}` : w;
    if (ctx.measureText(test).width > 800 && line) {
      ctx.fillText(line, 136, y);
      line = w;
      y += 92;
    } else {
      line = test;
    }
  }
  if (line) {
    ctx.fillText(line, 136, y);
    y += 92;
  }

  // Club
  if (input.club && input.club !== "N/A") {
    ctx.fillStyle = "#475569";
    ctx.font = "600 38px system-ui, -apple-system, sans-serif";
    ctx.fillText(input.club.slice(0, 40), 136, y + 10);
    y += 72;
  }

  // Divider
  ctx.fillStyle = "#E2E8F0";
  ctx.fillRect(136, y + 32, 808, 3);

  // Highlight block
  const hiY = y + 130;
  if (input.highlightLabel) {
    ctx.fillStyle = "#EA580C";
    ctx.font = "bold 30px system-ui, -apple-system, sans-serif";
    ctx.fillText(input.highlightLabel.toUpperCase(), 136, hiY);
  }
  if (input.highlightDetail) {
    ctx.fillStyle = "#073436";
    ctx.font = "700 48px system-ui, -apple-system, sans-serif";
    ctx.fillText(input.highlightDetail.slice(0, 32), 136, hiY + 72);
  }

  // Medal counts if any
  if (input.medals && (input.medals.gold + input.medals.silver + input.medals.bronze > 0)) {
    const medalLine = `🥇 ${input.medals.gold}   🥈 ${input.medals.silver}   🥉 ${input.medals.bronze}`;
    ctx.fillStyle = "#0A5557";
    ctx.font = "bold 46px system-ui, -apple-system, sans-serif";
    ctx.fillText(medalLine, 136, 1360);
  }

  // Footer URL
  ctx.fillStyle = "#64748B";
  ctx.font = "600 32px system-ui, -apple-system, sans-serif";
  ctx.fillText(`sailorpath.com/sailors/${input.handle}`, 136, 1480);

  ctx.fillStyle = "#99D5D6";
  ctx.font = "600 32px system-ui, -apple-system, sans-serif";
  ctx.fillText("Race-by-race scorecards & verified regatta history", 140, 1740);

  return new Promise((resolve) => canvas.toBlob((blob) => resolve(blob), "image/png"));
}
