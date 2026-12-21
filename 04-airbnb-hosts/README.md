# Case 4: Do multi-listing Airbnb hosts price differently? (Boston)

Independent analysis using public data. Not affiliated with or endorsed by Airbnb.

![Price vs expected by host type](outputs/chart1_host_type_vs_expected.png)

## 1. The question
Do hosts with many listings price differently from single-listing hosts, once you account for what they are renting and where? And do guests describe their stays differently?

## 2. The data
Inside Airbnb, Boston, snapshot of 19 September 2026 (detailed listings and detailed reviews, CC BY 4.0). Inside Airbnb is an independent project that collects public Airbnb listing pages; it is not Airbnb's own data. 4,368 listings; 3,486 have a price; after trimming the top and bottom 1% of prices (about USD 42 to 1,337) 3,418 remain. Sources and terms: `docs/data_sources.md`. Raw files are not stored in this repo.

## 3. The analysis
**Pricing**
- Host type from `calculated_host_listings_count`: single (1), small (2 to 4), multi (5+).
- Regression (OLS, robust errors) of log price on host type plus room type, guests, bedrooms, bathrooms, beds, reviews, rating, availability and neighbourhood.
- ML cross-check: a gradient boosting model predicts price from listing features only (no host type), using 5-fold out-of-fold predictions. Host-type groups are then compared on how far they sit above or below expected price.
- Missing bedrooms, beds, bathrooms and rating are median-filled with indicator flags. Two columns were completely empty in this snapshot, so bathrooms are parsed from `bathrooms_text`.

**Review text (NLP)**
- A random sample of 100,000 reviews, reduced by a rough English filter to 70,632. 62,108 reviews matched priced listings (2,630 listings).
- Sentiment: VADER compound score (-1 to +1). Topics: keyword flags for clean, location, noise, host and check-in.
- Each outcome regressed on host type with room type and neighbourhood controls, standard errors clustered by listing.

## 4. What we found
**Pricing**
1. Raw gap: within a room type, multi-listing hosts' median price is lower: about 10% for entire homes (289 vs 322 USD) and about 17% for private rooms (113 vs 137 USD).
2. After controls the gap disappears. Multi vs single: -0.6% (95% CI -5.2% to +4.3%, p = 0.82). Small vs single: -4.4% (CI -9.4% to +0.7%, p = 0.09).
3. The ML cross-check agrees. Out-of-fold R2 0.63, mean error about USD 96. Against expected price: single +0.5%, small -2.5%, multi +0.4%; multi vs single p = 0.985.
4. Price drivers: room type (0.30), guest capacity (0.27), and location (latitude and longitude about 0.25).
5. The raw discount reflects different listings (type, size, place), not different pricing behaviour. The intervals rule out a difference much larger than about 5%.

![Price vs expected by host type](outputs/chart1_host_type_vs_expected.png)

**Review text**
![Review topics](outputs/chart2_review_topics.png)

6. Guests do describe stays differently. After controls, reviews of multi-listing hosts have lower sentiment (-0.059, CI -0.069 to -0.049) and mention noise more often (+3.9 percentage points, CI 3.1 to 4.6), cleanliness (+5.6 points), check-in (+2.9 points) and the host less often (-3.9 points).
7. The apparent location gap (43.6% vs 32.8% raw) disappears once neighbourhood and room type are held constant (+0.04 points, p = 0.96): it was geography, not host type.
8. Small hosts (2 to 4 listings) show only weak effects (sentiment p = 0.024, noise p = 0.026) that would not survive a multiple-testing correction.
9. Summary: multi-listing hosts price like comparable single-listing hosts, but their guests talk about noise, check-in and cleanliness more and about the host less. Reasons are not identified.

## 5. What a business or policymaker could do
1. Do not assume professional hosts undercut single hosts on price in Boston; compared like for like, the data shows no such effect.
2. The expected-price model can flag listings priced far above or below comparable ones (for hosts, or for platform quality checks).
3. Noise and check-in mentions are worth monitoring for multi-listing operators, since they differ from single hosts even after controlling for neighbourhood.
4. Next steps: amenities, review-level negation handling, and calendar data to compare occupancy and revenue, not just asking prices.

## Limitations
- Prices are asking prices, not what guests paid. About 20% of listings have no price and were dropped.
- One city, one snapshot; results do not generalise to other markets.
- Host type counts listings within this snapshot only; a host with listings elsewhere is not captured.
- Observational data: no causal claims. The pricing model was not tuned.
- Keyword flags do not read negation: "clean" can be praise or a complaint. VADER is a general-purpose sentiment lexicon and compresses long positive reviews near +1. The English filter is crude.
- Reviews are a random 100,000-review sample, only for priced listings, and are self-selected by guests who chose to write.
- Twelve review tests were run; only the multi-listing results are robust to correcting for that.

## Files
- `notebooks/01_inspect.ipynb`: all code
- `data/clean/host_type_vs_expected.csv`, `data/clean/review_text_vs_host_type.csv`: result tables
- `outputs/`: the two charts