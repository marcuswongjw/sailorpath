---
marp: true
theme: default
paginate: true
header: "International X-15 Class · X-15 Performance Index (Beta v1.0)"
footer: "SailorPath · December 2026"
---

# X-15 Performance Index — Beta (v1.0)
### A Calendar-Aware, Strength-of-Field Index for One-Design Wingfoil Racing

**Prepared by SailorPath**  
*Updated December 2026 with verified Ibiza Worlds + Asian Cup Thailand data & 2027 Calendar*

---

## 1. Why Move Beyond Additive Points (v0.2 → v1.0)?

* **2027 Calendar Asymmetry:** Europe (8–9 stops) and the Americas (7–8 stops) run far more events than Asia (5 stops, with an 8-month gap from March to September). Additive Best-6 rewards travel volume over speed.
* **Real Fleet Structures:** Asian Cup ran Gold/Silver Senior Men splits, mixed-gender U17, and U19 World Champion Yana Li racing Senior Women on identical 6m/4.5m gear.
* **Bridge Signal:** 9 riders competed at both Ibiza Worlds and Asian Cup—giving real cross-event field strength data that static grades ignore.

---

## 2. Two Clear Standings

1. **X-15 Performance Index (`0–1000`):** *"Who is fastest right now?"*
   - Peak-Anchored **Best-3 Weighted Average** over an 18-month rolling window with Dynamic Event Strength.
2. **2027 Season Tour Standings:** *"Who is leading this year?"*
   - Calendar-year sum of **Best 4** raw event scores (resets 1 January).

---

## 3. Four Equipment-Aligned Ladders

| Ladder | Hardware Spec | Official Divisions | Live Filters |
| :--- | :--- | :--- | :--- |
| **Senior Men** | Carbon · `6.5m & 5m` | `Senior Men` (Gold + Silver unified) | `Master` |
| **Women** | Carbon · `6m & 4.5m` | `Senior Women`, `U19 Women` | `U19`, `Master` |
| **Youth (U19 & U17)** | Carbon · `6m/4.5m` & `5.5m/4m` | `U19/U17 Men`, `U19`, mixed `U17` | `U17`, `Female` |
| **Junior (U15 & U13)** | Alu mast · `5m/4m` & `4.5m` | `U15 & U13`, `Junior` | `U13`, `Female` |

*U17 Female remains in `U17` and is never merged into Senior Women.*

---

## 4. Dynamic Event Strength (`0–1000`) & Top-Heavy Curve

$$S_e = \min\big(1000,\; \text{TierFloor} + \text{FleetDepth} + \text{NationsBonus} + \text{FieldQuality}\big)$$

* **Tier Floor:** Worlds `600` · Youth Worlds `550` · Continentals `400` · Opens/Nationals `250`
* **Fleet Depth:** up to `250` ($50 \log_2 N_{\text{valid}}$) + **Nations:** up to `50` ($5 \times \text{nations}$)
* **Field Quality Bonus:** up to `+100` from prior indexes of top seeded attendees
* **Finish Curve:** $0.15 + 0.85 \times \left(\frac{N - P}{N - 1}\right)^{1.35}$

---

## 5. Peak-Anchored Best-3 & Smooth Decay

* **1 event:** `0.85 × E1` *(15% confirmation discount — keeps World Champions #1)*
* **2 events:** `0.60 × E1 + 0.40 × E2` *(100% weight)*
* **3+ events:** `0.50 × E1 + 0.30 × E2 + 0.20 × E3` *(100% weight)*
* **Smooth Decay:** Standard events hold `100%` for 12m, decay linearly to `0%` over 12–18m. Worlds holds `100%` for 18m (decay 18–24m) with rider-specific replacement on next valid Worlds.

---

## 6. Real-Data Baseline (Ibiza Worlds + Asian Cup 2026)

* **Senior Men:** 1. Kamil Manowiecki (`765.0`) · 2. Romain Ghio (`740.8`) · 3. Kai Mirel (`716.7`) · … Rafferty Read (`611.8`, 2 ev) · Henry Myers (`608.2`, 2 ev)
* **Women:** 1. Jette Koep (`722.5`) · 2. Pola Wawrzyniak (`667.8`) · 3. Yana Li (`651.0`, 2 ev, #1 U19)
* **Youth (U19/U17):** 1. Holland Vierling (`709.8`) · … 5. Mack Wong (`600.0`, 2 ev) · Ryo Bateman (`458.3`, #1 U17) · Victoria Chew (`378.1`, #1 U17 F)
* **Junior (U15/U13):** 1. Benjamin Almeida (`658.1`) · … 4. Thanawat Promwaen (`512.6`, 2 ev, #1 U13) · 5. Laizhi Andy Ji (`460.8`, 2 ev)
