# UPI app market share vs NPCI's 30% cap

**Question:** How close are the biggest UPI apps to NPCI's 30% market-share cap, and which way is each one moving?

**Tools:** Python, pandas, matplotlib (notebook: `notebooks/01_clean.ipynb`)

![UPI app share of volume vs the 30% cap](outputs/chart1_share_vs_cap.png)

## Background

NPCI limits any single third-party UPI app to 30% of total UPI transaction volume, measured over three rolling months. The deadline for complying was 31 December 2026 at the time of writing (22 December 2026). Business Standard reported on 30 November 2026 that NPCI is likely to extend it a third time. I could not find a confirmed extension, so this analysis treats the deadline as official but uncertain.

## Data

- NPCI's monthly "UPI Applications" files, January to November 2026 (11 files), downloaded by hand from NPCI's website. December 2026 had not been published yet.
- One row per app, with transaction volume (millions) and value (crore). I use the Total Volume column.
- Raw files are not in this repo (NPCI's data, not mine to redistribute). The cleaned monthly table is in `data/clean/upi_apps_monthly_clean.csv`.

## Method

1. Read the first sheet of each file. The layout changed between months (12 columns in Jan to Sept, 10 columns in Oct and Nov), so the script finds the header rows and the Total columns itself.
2. Normalised app names so the same app is one row across months (for example `Google Pay #`, `Google Pay` and `GooglePay #` become `Google Pay`).
3. Monthly share = app volume / sum of all app volume in that month's file.
4. Rolling 3-month share = app volume over 3 months / total volume over the same 3 months (volume-weighted, not an average of three percentages).
5. Straight-line trend (least squares on the 11 monthly shares) to see how far each app is from 30%.

## Findings

| App | Share Jan 2026 | Share Nov 2026 | Change (pp) | Volume growth Jan to Nov |
|---|---|---|---|---|
| PhonePe | 46.60% | 45.31% | -1.29 | +12.0% |
| Google Pay | 33.98% | 31.68% | -2.30 | +7.4% |
| Paytm | 7.80% | 7.92% | +0.11 | +16.9% |
| Navi | 3.33% | 5.54% | +2.20 | +91.4% |
| super.money | 1.40% | 1.65% | +0.25 | +35.4% |
| Whatsapp | 0.53% | 0.88% | +0.35 | +92.2% |

Total volume across all apps grew 15.2% over the same period (21.27 bn to 24.51 bn transactions).

1. **PhonePe is about 15 points over the cap, and its share is falling too slowly to close that gap on its own.** The rolling 3-month share was 45.40% in November. The trend is about -0.15 points a month, which on a straight line would take roughly 104 months to reach 30%.
2. **Google Pay is the app to watch.** Its rolling 3-month share was 32.00% in November, only 2 points over the cap, and it is falling about 0.22 points a month. On a straight line that reaches 30% in about 7.6 months, around mid-2027. This is an extrapolation of 11 data points, not a forecast.
3. **The two leaders are losing share because the market grows faster than they do, not because they are shrinking.** PhonePe's volume grew 12.0% and Google Pay's 7.4%, against 15.2% for the whole market. Together they still handle about 77% of volume (80.6% in January).
4. **Navi took most of the share the leaders lost.** PhonePe and Google Pay lost 3.59 points combined, and Navi gained 2.20 of them, with volume up 91%. Whatsapp also nearly doubled its volume from a small base. Paytm held at about 8%.

## Limitations

- **Share denominator:** shares are of the total in these files. In November that was 24.51 bn transactions, about 0.8% below the 24.72 bn headline figure I found for UPI that month. The October shares for PhonePe (45.34%) and Google Pay (32.09%) match the published values exactly, so the parsing is right, but NPCI's own compliance calculation may use a slightly different base.
- **The cap applies to third-party apps.** These files also list bank apps (Kotak, Axis, ICICI and others), which sit in the denominator. I did not separate the two groups.
- **Short window:** 11 months. The trend lines are descriptive, and a policy change or a promotion could break them.
- **App names:** I merged spelling variants by matching names, not by an official app ID. A rebrand within the year would show up as a new app.
- **Not day-adjusted:** monthly volumes are raw totals, so February (28 days) looks small. Shares are barely affected.
- **No December data**, and the deadline may be extended (see Background).

## A data problem I caught

In the January to March files, the largest numbers (PhonePe, Google Pay and Paytm, all above 1,000 million) were stored as text with commas. My first run read them as missing and silently dropped those three apps for those months. The cell checking for empty rows (3 in each affected file) and a comparison against NPCI's published October shares showed it. After the fix, all 11 files have 0 empty rows.

## Reproduce

1. Download the 11 monthly files from NPCI and save them as `data/raw/upi_apps_2026-Jan.xlsx` ... `upi_apps_2026-Nov.xlsx` (September is `...-Sept.xlsx`).
2. Run `notebooks/01_clean.ipynb` top to bottom.

## Files

- `notebooks/01_clean.ipynb`: parsing, name cleaning, shares, chart, summary table
- `data/clean/upi_apps_monthly_clean.csv`: app, month, volume, value, share, rolling 3-month share
- `outputs/chart1_share_vs_cap.png`: chart above

Source: NPCI, UPI Applications monthly statistics (npci.org.in). Analysis date: 22 December 2026.