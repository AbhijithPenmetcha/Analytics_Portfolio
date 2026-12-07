# Pricing Data Contract

## Project

**Project:** Pokéfolio: Pokémon TCG Product Strategy & Pricing Analytics

**Contract version:** 2.1  
**Last updated:** December 7, 2026  
**Implementation status:** Integrated and validated

## 1. Objective

Enable secondary-market pricing intelligence for Pokémon TCG product portfolio analysis through a reproducible, validated and source-attributed pricing architecture.

The pricing model supports commercial benchmarking, product segmentation, rarity valuation, collectible pricing differentiation and portfolio strategy research.

It does not attempt to estimate official retail revenue, profitability, sales volume or future market prices.

## 2. Source Status

| Attribute | Final Implementation |
|---|---|
| Selected marketplace | Cardmarket |
| Pricing source | Official downloadable price guide |
| Product metadata source | Official downloadable product catalogue |
| Marketplace identifier source | TCGdex source database |
| Currency | EUR |
| Product category | Pokémon Single |
| Category identifier | 51 |
| Pricing acquisition method | Direct JSON file download |
| Pricing snapshot | 2026-12-05T00:53:12+01:00 |
| Acquisition cost | $0.00 |
| TCGplayer integration | Excluded |
| TCGdex API pricing extraction | Disabled |
| Direct Cardmarket pricing integration | Completed |

### Source References

- Product catalogue: https://www.cardmarket.com/en/Magic/Data/Product-List
- Price guide: https://www.cardmarket.com/en/Magic/Data/Price-Guide
- TCGdex repository: https://github.com/tcgdex/cards-database
- Cardmarket public data announcement: https://insight.cardmarket.com/en/Articles/the-state-of-cardmarket-2024
- Cardmarket data access update: https://insight.cardmarket.com/en/Articles/whats-new-on-cardmarket-7-2025

Detailed source licensing and governance decisions are documented in `DATA_SOURCES.md`.

## 3. Source File Contract

### 3.1 Marketplace Product Catalogue

**File:** `products_singles_6.json`

| Source Field | Description |
|---|---|
| `idProduct` | Marketplace product identifier |
| `name` | Marketplace product name |
| `idCategory` | Marketplace category identifier |
| `categoryName` | Marketplace category name |
| `idExpansion` | Marketplace expansion identifier |
| `idMetacard` | Marketplace metacard identifier |
| `dateAdded` | Source product addition date |

Only records belonging to category 51 are eligible for pricing integration.

Invalid or placeholder source dates must not be interpreted as valid product release dates.

### 3.2 Marketplace Price Guide

**File:** `price_guide_6.json`

| Source Field | Description |
|---|---|
| `idProduct` | Marketplace product identifier |
| `idCategory` | Marketplace category identifier |
| `avg` | Standard average pricing field |
| `low` | Standard low pricing field |
| `trend` | Standard trend pricing field |
| `avg1` | Standard one-day average field |
| `avg7` | Standard seven-day average field |
| `avg30` | Standard thirty-day average field |
| `avg-holo` | Holo average pricing field |
| `low-holo` | Holo low pricing field |
| `trend-holo` | Holo trend pricing field |
| `avg1-holo` | Holo one-day average field |
| `avg7-holo` | Holo seven-day average field |
| `avg30-holo` | Holo thirty-day average field |

The source-level `createdAt` timestamp is preserved as the pricing snapshot timestamp.

Metric descriptions reflect the source field naming conventions. Exact marketplace calculation methodologies and transaction inclusion criteria remain subject to verification.

## 4. Record Granularity

The pricing architecture distinguishes three analytical grains.

| Data Layer | Record Granularity |
|---|---|
| Marketplace product | One record per marketplace and marketplace product identifier |
| Card-marketplace relationship | One record per validated card-marketplace-product association |
| Pricing observation | One record per card, marketplace product, marketplace, currency, pricing variant, price type and snapshot |

A catalogue card may correspond to multiple marketplace products representing different documented printings or collectible treatments.

A marketplace product identifier shared across multiple distinct catalogue cards is treated as ambiguous and excluded from the validated pricing population.

Pricing observations must not be joined directly to other one-to-many card relationships without controlling for duplication.

## 5. Relational Pricing Architecture

### 5.1 Marketplace Product Dimension

**Table:** `public.dim_marketplace_products`

Purpose:

- Preserve marketplace product identities.
- Retain marketplace product names.
- Retain marketplace expansion identifiers.
- Support marketplace-specific product reconciliation.

### 5.2 Card-Marketplace Bridge

**Table:** `public.bridge_card_marketplace`

Purpose:

- Associate TCGdex catalogue cards with validated marketplace products.
- Preserve card-to-product relationships.
- Retain available variant mapping metadata.
- Support one-to-many relationships between catalogue cards and marketplace products.

### 5.3 Pricing Fact Table

**Table:** `public.fact_card_prices`

| Field | Logical Data Type | Description |
|---|---|---|
| `price_id` | Integer identifier | Unique pricing observation identifier |
| `card_id` | Text | Associated TCGdex card identifier |
| `marketplace` | Text | Marketplace name |
| `marketplace_product_id` | Integer identifier | Marketplace product identifier |
| `currency` | Three-character code | Original marketplace currency |
| `variant` | Text | Marketplace pricing field group |
| `price_type` | Text | Original pricing metric identifier |
| `price_amount` | Decimal | Positive pricing observation |
| `source_updated_at` | Timestamp with time zone | Source pricing snapshot timestamp |
| `extracted_at` | Timestamp with time zone | Local extraction or processing timestamp |

The logical field definitions describe the analytical contract. Exact PostgreSQL types, constraints and indexes are maintained in the corresponding SQL schema files.

### Logical Uniqueness Rule

A pricing observation must be uniquely identifiable by the combination of:

- Card identifier
- Marketplace
- Marketplace product identifier
- Currency
- Pricing variant
- Price type
- Source snapshot timestamp

Repeated processing of the same source snapshot must not introduce duplicate analytical observations.

## 6. Pricing Metric Normalization

The source JSON price guide is transformed from a wide structure into a normalized pricing fact table.

Each eligible source pricing field becomes an individual pricing observation.

| Source Field | Normalized Variant | Normalized Price Type |
|---|---|---|
| `avg` | standard | avg |
| `low` | standard | low |
| `trend` | standard | trend |
| `avg1` | standard | avg1 |
| `avg7` | standard | avg7 |
| `avg30` | standard | avg30 |
| `avg-holo` | holo | avg |
| `low-holo` | holo | low |
| `trend-holo` | holo | trend |
| `avg1-holo` | holo | avg1 |
| `avg7-holo` | holo | avg7 |
| `avg30-holo` | holo | avg30 |

### Variant Interpretation

The normalized values `standard` and `holo` distinguish groups of Cardmarket pricing fields.

They must not automatically be interpreted as:

- Verified non-holographic and holographic physical printings
- Specific card conditions
- Specific card languages
- First-edition or unlimited-edition printings
- Independently verified collectible treatments

TCGdex variant mapping metadata is retained separately from the marketplace pricing field classification.

## 7. Marketplace Matching and Validation

Pricing integration uses explicit marketplace identifiers rather than unrestricted fuzzy name matching.

### 7.1 Validation Procedure

1. Extract card-level and variant-level Cardmarket identifiers from TCGdex source definitions.
2. Extract expansion-level Cardmarket identifiers from TCGdex set definitions.
3. Deduplicate card-product relationships.
4. Exclude marketplace identifiers associated with multiple distinct catalogue cards.
5. Match identifiers against the official Cardmarket product catalogue.
6. Restrict the population to Pokémon Single products.
7. Require an available positive standard or holo average.
8. Compare normalized card names.
9. Validate marketplace expansion identifiers.
10. Retain only relationships satisfying the applicable validation criteria.

### 7.2 Name Normalization

Name comparison incorporates controlled normalization procedures, including:

- Case normalization
- Unicode normalization
- Removal of bracketed marketplace descriptors
- Removal of numeric level annotations
- Limited documented spelling normalization
- Removal of non-alphanumeric characters

Meaningful card identity distinctions are preserved where possible.

Name normalization does not establish complete printing-level equivalence.

### 7.3 Expansion Validation

The marketplace expansion identifier associated with a product must match an explicit marketplace expansion identifier documented for its corresponding TCGdex expansion.

Missing or inconsistent expansion mappings are excluded from the final validated pricing population.

This conservative approach may exclude legitimate promotional printings and alternative marketplace products.

### 7.4 Validation Results

| Metric | Result |
|---|---:|
| Physical catalogue cards | 21,439 |
| Physical cards with marketplace identifiers | 20,630 |
| Unique card-product pairs before final validation | 22,724 |
| Shared marketplace identifiers | 747 |
| Cards affected by shared identifiers | 1,591 |
| Unambiguous, name-matched candidate cards | 18,694 |
| Expansion-validated card-product pairs | 18,398 |
| Final distinct validated priced cards | 17,696 |
| Final validated physical coverage | 82.54% |

The matching procedure prioritizes association reliability over maximum pricing coverage.

## 8. Data Quality Rules

### Identifier Integrity

- Preserve original TCGdex card identifiers.
- Preserve original Cardmarket product identifiers.
- Validate card identifiers against the card dimension.
- Validate marketplace products against the marketplace product dimension.
- Prevent duplicate card-product relationships.
- Exclude ambiguous marketplace identifiers.

### Pricing Integrity

- Preserve original marketplace currencies.
- Use EUR exclusively for the integrated pricing dataset.
- Never replace missing prices with zero.
- Exclude missing pricing observations.
- Exclude zero-valued pricing observations from positive benchmarks.
- Reject negative pricing values.
- Preserve original source metric identifiers.
- Prevent duplicate pricing observations.

### Temporal Integrity

- Preserve source pricing snapshot timestamps.
- Store timestamps using time-zone-aware representations.
- Distinguish source update timestamps from extraction timestamps.
- Use a consistent pricing snapshot for cross-sectional comparisons.
- Do not interpret rolling pricing-window fields as independently collected historical observations.

### Analytical Integrity

- Separate physical and digital product formats.
- Preserve unavailable pricing benchmarks as null.
- Retain unpriced physical cards in coverage denominators.
- Aggregate pricing observations to the intended analytical grain before joining other datasets.
- Avoid treating multiple marketplace products as multiple unique catalogue cards.

## 9. Final Pricing Reconciliation

### 9.1 Relational Records

| Dataset | Records |
|---|---:|
| Marketplace product dimension | 18,398 |
| Card-marketplace bridge | 18,398 |
| Pricing fact table | 190,716 |
| Total pricing integration records | 227,512 |

### 9.2 Pricing Observations by Metric

| Metric | Positive Observations |
|---|---:|
| avg | 29,486 |
| low | 30,078 |
| trend | 32,788 |
| avg1 | 32,788 |
| avg7 | 32,788 |
| avg30 | 32,788 |
| Total | 190,716 |

### 9.3 Pricing Observations by Variant

| Variant | Observations |
|---|---:|
| standard | 110,280 |
| holo | 80,436 |
| Total | 190,716 |

### 9.4 Excluded Source Values

| Exclusion Reason | Values |
|---|---:|
| Missing | 26,052 |
| Zero | 4,008 |
| Total | 30,060 |

These exclusions relate to individual pricing fields within validated marketplace products, rather than excluded catalogue cards.

## 10. Analytical Pricing Benchmarks

### 10.1 Marketplace Product Benchmark

The primary marketplace product benchmark is the positive `avg` pricing observation associated with a validated marketplace product.

The corresponding holo benchmark is the positive `avg-holo` observation.

Both metrics are preserved separately.

### 10.2 Card-Level Standard Pricing Benchmark

For each physical catalogue card, calculate the median of available positive standard average pricing observations across its validated marketplace products within the selected snapshot.

**Formula:**

Card-level standard benchmark = Median of validated marketplace product `avg` values.

Each marketplace product contributes one available standard average value.

### 10.3 Card-Level Holo Pricing Benchmark

For each physical catalogue card, calculate the median of available positive holo average pricing observations across its validated marketplace products within the selected snapshot.

**Formula:**

Card-level holo benchmark = Median of validated marketplace product `avg-holo` values.

Standard and holo benchmarks are calculated independently.

### Benchmark Interpretation

The card-level benchmark represents a descriptive summary of associated marketplace products.

It is not:

- A transaction-weighted average
- An official retail price
- A verified base-printing price
- A guaranteed purchase or resale price
- A measure of total market value

Multiple marketplace products may represent materially different collectible printings. The median benchmark reduces sensitivity to extreme values but does not eliminate underlying printing differences.

## 11. Analytical KPI Definitions

### 11.1 Validated Pricing Coverage

Validated pricing coverage = Distinct physical cards with validated pricing / Total physical catalogue cards × 100.

| Coverage Metric | Cards | Coverage |
|---|---:|---:|
| Validated pricing | 17,696 | 82.54% |
| Standard pricing benchmark | 17,691 | 82.52% |
| Holo pricing benchmark | 11,091 | 51.73% |

Standard and holo coverage overlap and must not be added together.

### 11.2 Portfolio Price Segmentation

Physical cards are assigned to mutually exclusive pricing tiers using their card-level standard pricing benchmark.

| Tier | Benchmark Range | Sort Order |
|---|---|---:|
| Unavailable | Null | 0 |
| Under EUR 1 | Below €1 | 1 |
| EUR 1-4.99 | €1 to below €5 | 2 |
| EUR 5-19.99 | €5 to below €20 | 3 |
| EUR 20-99.99 | €20 to below €100 | 4 |
| EUR 100+ | €100 and above | 5 |

Price-tier shares must explicitly identify whether the denominator is the complete physical catalogue or only cards with available standard pricing.

### 11.3 Rarity Valuation Index

Rarity valuation index = Median standard pricing benchmark for the selected rarity / Median standard pricing benchmark for the applicable reference portfolio.

An index above 1 indicates a higher median benchmark relative to the reference population.

An index below 1 indicates a lower median benchmark.

The reference population and eligibility filters must be documented and applied consistently.

This index does not isolate the causal effect of rarity on price.

### 11.4 Paired Pricing Ratio

Paired pricing ratio = Marketplace product holo average / Marketplace product standard average.

Only products with both positive pricing observations are eligible.

Interpretation:

- Ratio above 1: Higher holo pricing metric.
- Ratio equal to 1: Equal pricing metrics.
- Ratio below 1: Lower holo pricing metric.

Group-level comparisons use the median of individual paired ratios rather than the ratio of independently calculated group medians.

The paired pricing analysis applies a minimum threshold of 30 eligible marketplace products per reported rarity group.

This threshold is an analyst-selected descriptive reporting safeguard, not a statistical significance test.

### 11.5 Relative Pricing Window Signal

Relative pricing window difference = (Standard `avg7` / Standard `avg30` − 1) × 100.

Eligibility:

- Positive standard `avg7`.
- Standard `avg30` of at least €5.

Classification:

| Signal | Relative Difference |
|---|---|
| Higher avg7 signal | At least +20% |
| Lower avg7 signal | At most −20% |
| Within 20% band | Between −20% and +20%, excluding endpoints |

The €5 eligibility threshold and 20% classification boundaries are analyst-selected exploratory parameters.

These signals compare overlapping pricing-window metrics from one snapshot. They do not establish historical price movements, investment returns or future price direction.

## 12. Analytical and Dashboard Views

### 12.1 Regular Analytical Views

| View | Purpose |
|---|---|
| `analytics.vw_marketplace_pricing` | Marketplace product-level pricing analysis |
| `analytics.vw_card_pricing` | Physical card-level pricing benchmarks and coverage |

### 12.2 Materialized Dashboard Views

| View | Grain | Records |
|---|---|---:|
| `dashboard.mv_marketplace_pricing` | Marketplace product and pricing snapshot | 18,398 |
| `dashboard.mv_card_pricing` | Physical catalogue card | 21,439 |

The dashboard pricing architecture reuses precomputed metadata and marketplace pricing datasets to avoid repeatedly executing expensive analytical joins.

### Dependency Order

1. `dashboard.mv_card_portfolio`
2. `dashboard.mv_marketplace_pricing`
3. `dashboard.mv_card_pricing`

Materialized views require explicit refreshing when their underlying data changes.

The optimized dashboard creation script is maintained in:

`sql/views/03_create_dashboard_views.sql`

### Performance Verification

A series-level aggregation benchmark against the materialized card pricing dataset was reported with an execution time of 27.421 milliseconds.

This measurement applies to the tested query and execution environment. It does not establish a universal dashboard response time or a quantified improvement against an identical regular-view benchmark.

## 13. Implemented Commercial Pricing Analyses

The pricing analytical module is maintained in:

`sql/analysis/08_commercial_pricing_intelligence.sql`

| Query | Business Application | Analytical Technique |
|---|---|---|
| Q1 | Portfolio price segmentation | Conditional aggregation and price tiers |
| Q2 | Rarity valuation benchmarking | Median, percentiles and relative valuation index |
| Q3 | Product series valuation | Grouped distribution and coverage analysis |
| Q4 | Paired pricing differentiation | Paired ratios, median differences and minimum sample thresholds |
| Q5 | Relative pricing window signals | Relative differences, rule-based segmentation and window ranking |

The five pricing analyses complement the existing product portfolio, historical release, expansion benchmarking, character representation, assortment opportunity, rarity strategy and illustrator strategy modules.

## 14. Analytical Limitations

### Secondary-Market Interpretation

Secondary-market pricing does not establish:

- Official Pokémon retail pricing
- Company revenue
- Profit margins
- Sales volume
- Inventory availability
- Direct consumer demand
- Market share

### Coverage and Selection Bias

Pricing coverage varies across product series, rarities and product segments.

Missing or excluded marketplace relationships may disproportionately affect particular historical collections, promotional products and trainer kits.

Analyses must report coverage alongside valuation comparisons where relevant.

### Marketplace Product Comparability

Marketplace product associations may represent different collectible printings, treatments or promotional variants.

Available pricing fields do not consistently identify condition, language, grading status or other product characteristics.

### Temporal Limitations

The integrated pricing dataset contains one source snapshot.

The `avg1`, `avg7` and `avg30` fields do not constitute a historical time series.

Longitudinal analysis requires independently collected and consistently validated snapshots over time.

### Causal Limitations

Observed valuation differences cannot independently establish the causal effects of rarity, character selection, artwork, card age, scarcity or collectible treatment.

The project uses descriptive commercial benchmarking rather than causal inference or price forecasting.

## 15. Governance and Publication

- Obtain production pricing data directly from official Cardmarket downloadable datasets.
- Preserve marketplace attribution and source timestamps.
- Maintain raw and processed pricing data locally.
- Exclude raw marketplace datasets from public version control.
- Exclude database backups and credentials from public distribution.
- Keep Power BI files containing embedded marketplace data local.
- Publish only appropriately reviewed derived findings and visualizations.
- Keep TCGdex API pricing extraction disabled.
- Do not integrate additional marketplaces without a separate governance review.

The project does not interpret public data availability as unrestricted permission to redistribute all source content.

Detailed governance decisions are maintained in `DATA_SOURCES.md`.

## 16. Reproducibility

The pricing pipeline follows the following sequence:

1. Download official Cardmarket source files.
2. Profile marketplace product and pricing records.
3. Extract TCGdex marketplace identifiers.
4. Audit card-product matching.
5. Validate expansion associations.
6. Transform eligible pricing fields into normalized observations.
7. Load marketplace dimensions, relationships and pricing facts into PostgreSQL.
8. Reconcile database records against processed source datasets.
9. Create analytical pricing views.
10. Execute commercial pricing analyses.
11. Materialize dashboard-ready pricing datasets.
12. Verify analytical record counts and query performance.

All processing should preserve source provenance and avoid silently modifying original source files.

## 17. Final Implementation Status

| Component | Status |
|---|---|
| Metadata extraction | Completed |
| Preliminary pricing feasibility assessment | Completed |
| Pricing source selection | Completed |
| Direct Cardmarket data acquisition | Completed |
| Marketplace identifier extraction | Completed |
| Card-product matching validation | Completed |
| Expansion identifier validation | Completed |
| Pricing transformation | Completed |
| PostgreSQL pricing schema | Completed |
| Pricing data load | Completed |
| Relational record reconciliation | Completed |
| Commercial pricing SQL analyses | Completed |
| Analytical pricing views | Completed |
| Materialized dashboard pricing views | Completed |
| Dashboard pricing record reconciliation | Completed |
| Benchmark query performance verification | Completed |
| Power BI pricing dashboard | Completed |
| Final publication review | Conservative scope selected; raw data and PBIX excluded |
| Detailed marketplace metric calculation conventions | Source limitation; not independently verified |
| Automated recurring pricing refresh | Outside current project scope |

The pricing data contract reflects the December 5, 2026 Cardmarket snapshot and completed pricing dashboard. The December 7 documentation update does not change the source snapshot.