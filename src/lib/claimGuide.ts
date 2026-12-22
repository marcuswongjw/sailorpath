export const CLAIM_GUIDE_SLUG = "how-to-claim-your-sailorpath-profile";

export const CLAIM_GUIDE_ARTICLE = {
  slug: CLAIM_GUIDE_SLUG,
  title: "How to claim your SailorPath profile",
  summary: "Find your existing public sailor profile, check the match and submit a claim for review.",
  body: `Your published sailing results may already have a home on SailorPath. You can browse public profiles and scorecards without an account. If you are the sailor or their parent or guardian, you can request verified management of the matching public profile.

An approved claim lets you manage that profile and its privacy controls. Here is how to get started.

## Find the right profile

Open Claim a sailor profile and search by sailor name or sail number. Use the link below to get started.

Check the results belong to the right sailor before continuing. Similar names or a familiar club are not enough on their own; use the available race history and sail-number details to check the match.

## Sign in and submit a request

Sign in or create an account, then select Claim this profile on the matching sailor page. Choose your relationship and add a short verification note with enough context for the team to check the connection.

Admins can see your account email and the verification note. Do not include passwords, identity documents or private diary details.

Creating an account does not automatically create or claim a public sailor profile. Claim requests are reviewed before management access is granted.

## Keep public profiles and private logbooks separate

Your private logbook belongs to your signed-in account. You do not need to claim a public profile to use your own logbook.

Claiming a sailor profile does not give access to another account’s journal. This also applies to parent and guardian claims.

## If the record needs a correction

If you cannot find the right profile, try another spelling or the sail number. If a result is missing, a profile appears duplicated or a detail is incorrect, contact SailorPath support with the sailor or regatta name and a source.

Start by finding your existing profile.`,
  kind: "product_update" as const,
  authorDisplayName: "SailorPath",
  publishedAt: "2026-12-18T09:52:00.000Z",
  updatedAt: "2026-12-18T09:52:00.000Z",
  relatedClass: null,
  relatedRegion: "International",
  sourceUrl: "https://sailorpath.com/claim-profile?ref=site_claim_guide_202612",
  sourceLabel: "Find and claim a profile",
  tags: ["product", "profiles", "claims", "privacy", "guide"],
  imageUrl: "/news/ui-login-desktop.png",
  imageAlt: "SailorPath sign-in page showing the account sign-in options used before submitting a profile claim.",
  imageCaption: "Sign in before submitting a profile claim.",
  imageCredit: "Screenshot: SailorPath",
  imageCreditUrl: "https://sailorpath.com/login",
};

export const CLAIM_GUIDE_FAQS = [
  {
    question: "What does an approved claim enable?",
    answer: "Verified management of the matched public sailor profile and its privacy controls.",
  },
  {
    question: "Do I need to claim a profile to browse results?",
    answer: "No. Public profiles and results can be browsed without an account.",
  },
  {
    question: "Is my private logbook part of a profile claim?",
    answer: "Your private logbook belongs to your account and needs no profile claim. A claim does not open another account’s journal.",
  },
  {
    question: "What happens after I submit?",
    answer: "Your request goes for review. Management access follows approval.",
  },
] as const;
