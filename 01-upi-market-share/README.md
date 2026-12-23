# UPI app market share vs NPCI's 30% cap

**Question:** How close are the biggest UPI apps to NPCI's 30% market-share cap, and which way is each one moving?

**Tools:** Python, pandas, matplotlib (`notebooks/01_clean.ipynb`)

![UPI app share of volume vs the 30% cap](outputs/chart1_share_vs_cap.png)

## Background

NPCI caps any single third-party UPI app at 30% of total UPI volume, checked on a rolling 3-month basis. When I wrote this (22 December 2026), the compliance deadline was 31 December 2026. Business Standard reported on 30 November 2026 that a third extension looked likely, though I didn't see an official confirmation—so I'm treating the deadline as on the books, just shaky.

## Data

- NPCI's monthly "UPI Applications" Excel files for Jan–Nov 2026 (11 files), pulled manually from NPCI. December wasn't out yet.
- Each row is an app with volume (millions) and value (crore); I use total volume.
- Raw files aren't in the repo. The cleaned table is `data/clean/upi_apps_monthly_clean.csv`.

## Method

1. Parse sheet 0 per file. Column counts shifted from 12 (Jan–Sep) to 10 (Oct–Nov), so the parser finds the `rank = 1` start, drops any explicit `Total` rows, and detects the volume column dynamically.
2. Normalise app names so variants collapse to one entity (e.g., `Google Pay #`, `Google Pay  #`, and `Google Pay` → `Google Pay`), while keeping `#` (TPAP) flags per month instead of overwriting history.
3. Monthly share = app volume / sum of all app volumes in that month (asserted to sum to 100%).
4. Rolling 3-month share = 3-month app volume / 3-month total volume (volume-weighted, not a mean of percentages).
5. Fit OLS straight lines to the 11 monthly shares (`R²` included) as a sanity check on direction, not a real forecast.

## Findings

| App | Share Jan 2026 | Share Nov 2026 | Change (pp) | Volume growth Jan–Nov |
|---|---:|---:|---:|---:|
| PhonePe | 46.60% | 45.31% | -1.29 | +12.0% |
| Google Pay | 33.98% | 31.68% | -2.30 | +7.4% |
| Paytm | 7.80% | 7.92% | +0.11 | +16.9% |
| Navi | 3.33% | 5.54% | +2.20 | +91.4% |
| super.money | 1.40% | 1.65% | +0.25 | +35.4% |
| Whatsapp | 0.53% | 0.88% | +0.35 | +92.2% |

Total volume across all listed apps grew 15.2% (21.27 bn to 24.51 bn).

1. **PhonePe is still nowhere near compliant.** Nov rolling 3M share was 45.40%, drifting at -0.148 pp/month (`R² = 0.86`)—roughly 104 months on a straight line to hit 30%.
2. **Google Pay is the one actually close.** Nov rolling 3M share was 32.00%, slipping at -0.222 pp/month (`R² = 0.98`), which hits 30% in ~7.6 months on a linear fit (~mid-2027). Still an 11-point extrapolation, not a promise.
3. **Market growth is doing the heavy lifting.** PhonePe (+12.0%) and Google Pay (+7.4%) both grew, just slower than the 15.2% market. Combined share moved from 80.6% to ~77%.
4. **Navi absorbed most of the leaders' drop.** Leaders gave up 3.59 pp combined; Navi picked up 2.20 pp (+91.4% volume). Whatsapp nearly doubled from a tiny base; Paytm stayed around 8%.

## Limitations

- **Denominator mismatch:** Nov total here (24.51 bn) is ~0.85% below the 24.72 bn headline figure I noted. Oct shares for PhonePe (45.34%) and Google Pay (32.09%) match published numbers, so parsing is solid, though NPCI's internal compliance base could differ.
- **Bank apps stay in the base:** Bank apps (Kotak, Axis, ICICI, etc.) aren't stripped out of the denominator.
- **Short window & linear bias:** 11 months is thin; promos or policy shifts break straight lines fast.
- **Name matching & `#` drift:** Merging is string/key-based (no official app ID), and 40 apps flipped their `#` marker across months in the raw files.
- **Calendar effects & missing Dec:** No day-adjustment (Feb looks smaller) and no Dec 2026 file yet.

## A data problem I caught

Early Jan–Mar volumes above 1,000M (PhonePe, Google Pay, Paytm) came in as comma-formatted strings, so my first pass coerced them to `NaN` and dropped those 3 rows per month. The null check caught it; after fixing `num()`, all 11 files had 0 volume nulls.

## Reproduce

1. Save NPCI's 11 files as `data/raw/upi_apps_2026-Jan.xlsx` ... `data/raw/upi_apps_2026-Nov.xlsx` (`...-Sept.xlsx` for September).
2. Run `notebooks/01_clean.ipynb` top to bottom.

## Files

- `notebooks/01_clean.ipynb` — ingestion, audit checks, shares, chart, summary stats
- `data/clean/upi_apps_monthly_clean.csv` — cleaned monthly & rolling 3M table
- `outputs/chart1_share_vs_cap.png` — share vs. 30% cap chart

Source: NPCI UPI Applications monthly statistics (`npci.org.in`). Analysis date: 22 December 2026.