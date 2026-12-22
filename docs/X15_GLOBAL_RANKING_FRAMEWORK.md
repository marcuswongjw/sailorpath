# X-15 Performance Index — Beta (v1.0)

**Redesigned Framework for International X-15 One-Design Wingfoil Racing**

- **Document Version:** `v1.0` (Updated 22 December 2026 — supersedes additive `v0.2` Best-6 draft)
- **Status:** Independent SailorPath Beta framework, stress-tested against the inaugural **2026 Ibiza World Championships**, the **2026 X-15 Asian Cup (Thailand)**, and the **2027 International X-15 Calendar**.
- **Scope:** International X-15 one-design racing. Kept completely separate from Singapore national dinghy rankings and open WingFoil / iQFOiL standings.

---

## Why We Replaced v0.2 (Additive Best-6)

Testing the v0.2 additive points model against real results from **Ibiza Worlds (Nov 2026)** and **Asian Cup Thailand (Dec 2026)** plus the **2027 calendar** exposed four structural flaws:

1. **Calendar Asymmetry:** In 2027, Europe (8–9 stops) and the Americas (7–8 stops) have far higher event density than Asia (5 stops clustered in Jan–Feb and Oct–Dec, with an 8-month gap from March to September). An additive Best-6 sum rewards travel budget and event volume over sailing speed.
2. **Rigid Division Silos:** Real events regularly run combined fleets (e.g. mixed-gender `U17` at Asian Cup) and Gold/Silver splits (`Senior Men Gold` & `Silver` at Asian Cup), while U19 women like Yana Li race seamlessly in Senior Women on identical 6m/4.5m equipment.
3. **Static Grades Ignore Field Quality:** Fixed `200 / 100 / 50` grades ignore actual fleet depth and cross-event bridge riders (9 riders competed in both Ibiza Worlds and Asian Cup).
4. **Hard 365-Day Cliff Expiry:** Shifting annual regatta dates by 2–3 weeks creates artificial ranking drops.

---

## Core Architecture: Two Clear Views

1. **X-15 Performance Index (`0–1000`):** *"Who is fastest right now?"* — A **Peak-Anchored Best-3 Weighted Average** over a smooth 18-month rolling window, powered by **Dynamic Event Strength**.
2. **Calendar-Year Season Tour Standings:** *"Who is leading the 2027 season?"* — Simple sum of a rider's **best 4** raw event scores within the calendar year (resets 1 January).

---

## 1. Four Equipment-Aligned Ladders

Ladders follow both real Race Committee fleets and the official X-15 hardware specification ([`src/lib/x15.ts`](../src/lib/x15.ts)):

| Ladder | Hardware Spec | Mapped Official Divisions | Live Sub-Filters |
| :--- | :--- | :--- | :--- |
| **Senior Men** | Carbon mast · `6.5m & 5m` | `Senior Men` (Gold + Silver unified automatically) | `Master` |
| **Women (Senior & U19)** | Carbon mast · `6m & 4.5m` | `Senior Women`, `U19 Women`, `U19 and U17 Women` | `U19`, `Master` |
| **Youth (U19 & U17)** | Carbon mast · U19 (`6m/4.5m`) & U17 (`5.5m/4m`) | `U19 and U17 Men`, `U19`, mixed `U17` *(U17 Female stays here — never merged into Senior Women)* | `U17`, `Female` |
| **Junior (U15 & U13)** | Aluminium mast · `5m/4m` & `4.5m` | `U15 and U13`, `Junior` | `U13`, `Female` |

---

## 2. Valid Starters ($N$) & Gold/Silver Unification

- **Valid Starters ($N$):** Riders who started at least one race. Entries recorded solely as `DNS` or `DNC` across all races are excluded from $N$.
- **Race-Level vs. Series-Level Penalties:** Race-level penalties (`DSQ`, `UFD`, `BFD`, `RET`, `DNF`) retain valid starter status; series-level misconduct (`DGM` / RRS 69) is held for review.
- **Gold + Silver Unification:** When an event splits a division into Gold and Silver fleets (such as Asian Cup 2026 Senior Men: 10 Gold + 12 valid Silver = 22 valid starters), valid Gold starters are re-indexed $1 \dots N_{\text{gold}}$ and valid Silver starters $N_{\text{gold}}+1 \dots N_{\text{total}}$, while preserving each rider's official fleet label and fleet rank on their scorecard.

---

## 3. Dynamic Event Strength (`0–1000`)

Every scoring division at a verified X-15 event receives an objective **Event Strength ($S_e$)** capped at `1000`:

$$S_e = \min\Big(1000,\; \text{TierFloor} + \text{FleetDepth} + \text{NationsBonus} + \text{FieldQuality}\Big)$$

| Component | Formula / Values | Cap |
| :--- | :--- | :---: |
| **Tier Floor** | World Championship: `600` · Youth Worlds: `550` · Continental Championship: `400` · Class Circuit Open / National: `250` · Clinics/Exhibitions: `0` | `600` |
| **Fleet Depth** | $50 \times \log_2(\max(2, N_{\text{valid}}))$ | `250` |
| **Nations Bonus** | $5 \times \text{distinct nations among valid starters}$ | `50` |
| **Field Quality (Bridge Bonus)** | $\frac{1}{3}\sum(\text{top 3 attendee prior indexes}) \times 0.18$ | `100` |

**Minimum validity thresholds:** $N_{\text{valid}} \ge 3$ and $\ge 2$ completed races for World / Youth World / Continental Championships ($\ge 3$ completed races for Circuit Opens & Nationals).

---

## 4. Top-Heavy Finish Curve

A rider's single-event score rewards podiums and Gold Fleet finishes more strongly than back-of-fleet separations:

$$\text{EventScore} = S_e \times \left(0.15 + 0.85 \times \left(\frac{N - P}{N - 1}\right)^{1.35}\right)$$

*Rounded to one decimal place (`0.1`).*

---

## 5. Peak-Anchored Best-3 Weighted Average & Smooth Decay

### A. Smooth Rolling Time Decay
- **Standard Events (Continentals, Opens, Nationals):** `100%` weight for **12 months** (365 days), then linear decay from `100% → 0%` over **months 12–18** (365–548 days).
- **World & Youth World Championships:** `100%` weight for **18 months** (548 days), then linear decay to `0%` over **months 18–24** (548–730 days). Competing in a subsequent valid Worlds on the same ladder replaces the rider's prior Worlds result immediately (even if lower).

### B. Peak-Anchored Best-3 Index Formula
Eligible results are sorted by decayed `effectiveScore = rawScore × recencyWeight` descending, taking up to the **top 3**:

- **1 event sailed:** `0.85 × E1` *(15% single-event confirmation discount — protects reigning World Champions while still rewarding riders who confirm form across multiple regattas)*
- **2 events sailed:** `0.60 × E1 + 0.40 × E2` *(100% weight)*
- **3+ events sailed:** `0.50 × E1 + 0.30 × E2 + 0.20 × E3` *(100% weight — sailing 4–8 events upgrades your top 3 without infinitely stacking points)*

---

## 6. 2027 Calendar Alignment

- **Asia Q1 (Jan–Feb 2027):** Riders racing **Asian Cup (Dec '26) + 46th Singapore Open (Jan '27) + X-15 Games Malaysia / Langkawi (Feb '27)** reach full 3-event (`100%`) maturity by February and hold their Index through Asia's March–September lull.
- **Europe & Americas Summer (Mar–Sep 2027):** High-density stops (*America One Tour #1–#3, X-15 Games Italy/Poland/Scotland/Norway/UK, US Nationals, NA & SA Continentals*) build Field Quality and let riders upgrade their top 3 without burying Asian riders on volume.
- **Global Bridges (Oct–Dec 2027):** **2027 Worlds (Soma Bay, Egypt, Oct)** anchors Senior Men & Women; **2027 Youth Worlds (La Palma, Spain, Dec)** anchors Youth & Junior; **Hong Kong (Oct)** and **Thailand (Dec)** close the Asian season.

---

## 7. Real-Data Baseline (Ibiza Worlds + Asian Cup 2026)

*Computed from all 11 verified sheets (5 Ibiza Worlds + 6 Asian Cup) as of 21 December 2026:*

- **Senior Men** *(Ibiza Worlds `900.0`, Asian Cup `698.7`)*:
  1. Kamil Manowiecki (POL) — **765.0** *(1 ev)* · 2. Romain Ghio (FRA) — **740.8** *(1 ev)* · 3. Kai Mirel (USA) — **716.7** *(1 ev)* · … **Rafferty Read (GBR) — 611.8** *(2 ev)* · **Henry Myers (AUS) — 608.2** *(2 ev)* · **Era Lin (HKG) — 491.8** *(2 ev)*
- **Women (Senior & U19)** *(Ibiza Senior W `850.0`, Ibiza U19 W `715.4`, Asian Cup Senior W `554.6`)*:
  1. Jette Koep (GER) — **722.5** *(1 ev)* · 2. Pola Wawrzyniak (POL) — **667.8** *(1 ev)* · 3. **Yana Li (CHN) — 651.0** *(2 ev, #1 U19)* · 4. Marcelina Korszon (POL) — **614.6** *(1 ev)* · … **Alice Read (GBR) — 404.4** *(2 ev)*
- **Youth (U19 & U17)** *(Ibiza U19/U17 M `835.0`, Asian Cup U17 `539.2`, Asian Cup U19 `525.2`)*:
  1. Holland Vierling (USA) — **709.8** *(1 ev)* · 2. Baptiste Loire (FRA) — **677.4** *(1 ev)* · 3. Leo Zabell (ESP) — **645.5** *(1 ev)* · 4. Antoni Lutomski (POL) — **614.1** *(1 ev)* · 5. **Mack Wong (HKG) — 600.0** *(2 ev)* · … **Ryo En Hua Bateman (SGP) — 458.3** *(#1 U17)* · **Victoria Chew (SGP) — 378.1** *(#1 U17 Female)*
- **Junior (U15 & U13)** *(Ibiza U15/U13 `774.2`, Asian Cup Junior `582.8`)*:
  1. Benjamin Almeida (BRA) — **658.1** *(1 ev)* · 2. Harrison Doyle (USA) — **590.5** *(1 ev)* · 3. Kacper Hryniewicz (POL) — **525.3** *(1 ev)* · 4. **Thanawat Promwaen (Shane) (THA) — 512.6** *(2 ev, #1 U13)* · 5. **Laizhi Andy Ji (HKG) — 460.8** *(2 ev)*
