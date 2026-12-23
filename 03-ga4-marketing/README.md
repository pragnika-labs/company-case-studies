# Case 3: Which acquisition sources bring buyers? (Google Merchandise Store)

Independent analysis using public data. Not affiliated with or endorsed by Google.

**Live dashboard:** https://datastudio.google.com/reporting/6af69bbd-9337-421e-b390-45fe7a2274d6

![Dashboard](outputs/dashboard.png)

## 1. The question
Which acquisition sources bring users who go on to buy, and do the main channels (organic search, paid search, direct) convert differently?

## 2. The data
Google's public GA4 sample e-commerce dataset in BigQuery: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`. It has 92 daily tables from 1 Nov 2020 to 31 Jan 2021. Google obfuscates some values, so parts of the data are labelled `<Other>` or `(data deleted)`. Queried in the free BigQuery sandbox. Sources and terms: `docs/data_sources.md`. Raw events are not stored in this repo.

## 3. The analysis
Definitions:
- **User:** a distinct `user_pseudo_id`.
- **Source:** the `traffic_source` recorded on the user's earliest event in the window (the source that first acquired them).
- **Buyer:** a user with at least one `purchase` event in the window.
- **Buyer %:** buyers divided by users.

SQL files (in `sql/`):
1. `01_buyers_by_source_v1.sql`: first attempt (double-counts users, see section 4).
2. `02_reconcile_totals.sql`: distinct users and buyers across the whole window, used to check the totals.
3. `03_buyers_by_first_touch_source.sql`: final query, one row per user via an earliest-event subquery.

The final results feed a Looker Studio dashboard connected to BigQuery with a custom query.

## 4. What went wrong first, and how I caught it
My first query grouped events by each event's `traffic_source`. A user's recorded source can change between events, so one person appeared under several sources. I reconciled the totals against `COUNT(DISTINCT user_pseudo_id)`:

| | First query | Reconciled |
|---|---|---|
| Users | 333,388 | 270,154 |
| Buyers | 4,756 | 4,419 |

The first query overcounted users by about 23% and buyers by about 8%. It also produced two apparent findings that were not real: paid search seemed to convert worse than organic (0.98% vs 1.19%), and direct seemed to convert better. After assigning each user one first-touch source, both differences disappeared.

## 5. What we found
Overall: 270,154 users, 4,419 buyers, 1.64% buyer rate.

| Channel | Users | Buyers | Buyer % |
|---|---|---|---|
| google / organic | 93,041 | 1,428 | 1.53 |
| (direct) / (none) | 64,109 | 1,011 | 1.58 |
| google / cpc (paid search) | 14,282 | 218 | 1.53 |
| store's own domain / referral | 14,763 | 330 | 2.24 |

1. **The main channels convert about the same.** Organic, direct and paid search all sit between 1.5% and 1.6%. Two-proportion tests found no significant difference between direct and organic (p = 0.51) or paid and organic (p = 0.94).
2. **The store's own domain is the best named "source" (2.24%), but it is probably internal or cross-domain traffic, not a marketing channel.** It should not be ranked as a channel.
3. **31% of users (83,959) have an obfuscated source** (`<Other>` or `(data deleted)`). Their buyer rate (about 1.7%) is close to the overall rate. One small group, `(data deleted)`, shows 7.23% on 2,848 users, but it cannot be interpreted.
4. **Volume drives results, not conversion rate.** Organic search brings the most users (34%), then direct (24%).

## 6. What a business could do
1. **Judge paid search on cost per buyer.** It converts like organic, so the question is cost. This dataset has no spend data, so adding it is the next step.
2. **Fix source tracking.** Add the store's own domain to the referral exclusion list so internal traffic is not counted as a referral.
3. **Next analysis:** compare revenue per buyer and time to purchase by channel.

## Limitations
- Buyers are users who bought at any point in the 92 days, so users acquired late had less time to buy.
- Source is the first one recorded in the window, not necessarily the true first-ever source.
- A third of users have an obfuscated source.
- No cost or revenue data was used, so this says nothing about return on spend.
- It is a sample dataset from a demo store, so findings do not generalise to other businesses.

## Files
- `sql/`: the three queries
- `data/`: results exported from BigQuery (`buyers_by_first_touch_source.csv`, and the buyers_by_source_v1_double_counts.csv for comparison)
- `outputs/dashboard.png`: dashboard screenshot