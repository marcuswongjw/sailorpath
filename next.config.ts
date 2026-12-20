import type { NextConfig } from "next";
import bundleAnalyzer from "@next/bundle-analyzer";

const withBundleAnalyzer = bundleAnalyzer({
  enabled: process.env.ANALYZE === "true",
});

/** Host from NEXT_PUBLIC_SUPABASE_URL for CSP connect-src (Auth + Realtime). */
function supabaseConnectHosts(): string[] {
  const raw =
    process.env.NEXT_PUBLIC_SUPABASE_URL?.trim() ||
    process.env.SUPABASE_URL?.trim() ||
    "";
  if (!raw) return ["https://*.supabase.co", "wss://*.supabase.co"];
  try {
    const u = new URL(raw);
    return [`https://${u.host}`, `wss://${u.host}`];
  } catch {
    return ["https://*.supabase.co", "wss://*.supabase.co"];
  }
}

/**
 * CSP tuned for Next App Router + Supabase Auth.
 * `unsafe-inline` / `unsafe-eval` on script remain until nonce-based CSP is wired.
 */
const contentSecurityPolicy = [
  "default-src 'self'",
  "base-uri 'self'",
  "object-src 'none'",
  "frame-ancestors 'none'",
  "form-action 'self'",
  "script-src 'self' 'unsafe-inline' 'unsafe-eval'",
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob: https:",
  "font-src 'self' data:",
  `connect-src 'self' ${supabaseConnectHosts().join(" ")} https://*.upstash.io`,
  "worker-src 'self' blob:",
  "manifest-src 'self'",
].join("; ");

const securityHeaders = [
  { key: "X-Frame-Options", value: "DENY" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  {
    key: "Referrer-Policy",
    value: "strict-origin-when-cross-origin",
  },
  {
    key: "Permissions-Policy",
    value: "camera=(), microphone=(), geolocation=()",
  },
  // HTTPS only in production (browsers ignore on localhost http)
  {
    key: "Strict-Transport-Security",
    value: "max-age=63072000; includeSubDomains; preload",
  },
  {
    key: "Content-Security-Policy",
    value: contentSecurityPolicy,
  },
];

const nextConfig: NextConfig = {
  // Photo endpoints must never enter the shared optimiser cache. Proxy matching
  // alone does not intercept the platform image service; allow only brand assets.
  images: { localPatterns: [{ pathname: "/brand/**", search: "" }] },
  outputFileTracingIncludes: { "/*": ["./src/assets/fonts/Montserrat-Bold.ttf"], "/api/sailors/*/photo": ["./private/athlete-portraits/team-singapore/*", "./private/athlete-portraits/international/*"] },
  // Optimist Gold/Silver prerender the full board. Preview builds exceed
  // Next's 60s default and the deploy is marked failed.
  staticPageGenerationTimeout: 180,
  webpack(config, { dev, isServer }) {
    const splitChunks = config.optimization?.splitChunks;
    if (!dev && !isServer && splitChunks && typeof splitChunks === "object") {
      // Next's 20KB threshold duplicates small shared helpers across routes.
      // Keep its cache groups/runtime exclusions, but share smaller modules too.
      splitChunks.minSize = 4_000;
    }
    return config;
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: securityHeaders,
      },
    ];
  },
  async redirects() {
    return [
      {
        source: "/wingfoil",
        destination: "/sg/wingfoil",
        permanent: false,
      },
      {
        source: "/compare",
        destination: "/sg/optimist/compare",
        permanent: false,
      },
      {
        source: "/classes/x-15",
        destination: "/classes/x15",
        permanent: true,
      },
    ];
  },
};

export default withBundleAnalyzer(nextConfig);
