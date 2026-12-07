# Data Quality & Analytical Methodology

**Project:** Pokéfolio: Pokémon TCG Product Strategy & Pricing Analytics  
**Validation date:** December 5, 2026  
**Database:** PostgreSQL 17  
**Status:** Metadata and marketplace pricing analytical layers validated; dashboard-ready datasets materialized.

## 1. Dataset Scope

The analytical dataset integrates English-language Pokémon Trading Card Game metadata from TCGdex, Pokémon species information from PokéAPI and secondary-market pricing information from Cardmarket's official downloadable datasets.

### 1.1 Metadata Dataset

| Dataset | Records |
|---|---:|
| Product series | 21 |
| Expansions | 221 |
| Unique cards | 23,919 |
| Physical cards | 21,439 |
| Digital cards | 2,480 |
| Pokémon species | 1,025 |
| Card-species relationships | 20,286 |
| Card-type relationships | 20,461 |
| Pokémon-type relationships | 1,551 |
| Documented card variants | 30,957 |
| Type classifications | 29 |
| Total metadata relational records | 98,470 |

### 1.2 Marketplace Pricing Dataset

| Dataset | Records |
|---|---:|
| Validated marketplace products | 18,398 |
| Card-marketplace relationships | 18,398 |
| Pricing observations | 190,716 |
| Distinct validated priced cards | 17,696 |
| Total pricing integration records | 227,512 |

### 1.3 Integrated Database

| Metric | Result |
|---|---:|
| Metadata relational records | 98,470 |
| Pricing relational records | 227,512 |
| Total relational records | 325,982 |
| Relational tables | 12 |
| Regular analytical views | 8 |
| Materialized dashboard views | 8 |
| Business-focused SQL analyses | 40 |
| Primary data sources | 3 |
| Integrated pricing marketplaces | 1 |
| Pricing currency | EUR |
| Pricing snapshots | 1 |
| Data acquisition expenditure | $0.00 |

Relational record counts include dimensions, relationship tables and pricing observations. They do not represent unique cards, transactions or units sold.

Materialized dashboard records are derived from the relational database and are not included in the total relational record count.

## 2. Validation Framework

The data pipeline incorporates multiple validation stages:

- Source extraction and identifier reconciliation.
- Duplicate detection and referential integrity checks.
- Fifty automated metadata transformation validation checks.
- Transactional database loading and record-count reconciliation.
- Attribute completeness and categorical consistency profiling.
- Seven metadata analytical integrity checks.
- Analytical view grain and metric reconciliation.
- Marketplace product and pricing source profiling.
- Marketplace identifier ambiguity detection.
- Card-name and expansion-level matching validation.
- Pricing observation normalization and reconciliation.
- Materialized dashboard view reconciliation.
- PostgreSQL execution plan analysis.

All 50 metadata transformation checks, seven metadata analytical integrity checks and six original metadata analytical view validations passed.

The extracted card identifiers reconcile with the source expansion catalogue.

Pricing integration was subsequently validated through separate source profiling, matching, transformation, loading and analytical reconciliation procedures.

## 3. Metadata Data Quality Findings

### 3.1 Illustrator Completeness

Illustrator information is available for 23,207 cards, representing 97.02% of the catalogue.

Missing illustrator records are not uniformly distributed across product series and card categories. Illustrator concentration analysis must therefore be interpreted in the context of documentation coverage.

Missing illustrator values are preserved as NULL.

### 3.2 Variant Documentation

Variant information is documented for 16,669 cards, representing 69.69% of the complete catalogue.

All documented variant records in the integrated dataset are associated with physical cards.

| Population | Cards with Variant Documentation | Coverage |
|---|---:|---:|
| Complete catalogue | 16,669 | 69.69% |
| Physical catalogue | 16,669 | 77.75% |
| Digital catalogue | 0 | 0.00% |

Coverage varies substantially across product series.

Missing variant records do not establish that a card has no variants.

Physical variant strategy comparisons should incorporate documentation coverage and prioritize sufficiently documented populations.

### 3.3 Expansion Count Reconciliation

Six expansions contain differences between source-reported card totals and actual listed card records.

| Expansion | Reported | Listed |
|---|---:|---:|
| Jumbo cards | 160 | 0 |
| Radiant Collection | 25 | 0 |
| My First Battle | 48 | 34 |
| SM Trainer Kit (Lycanroc) | 30 | 18 |
| Sample | 10 | 0 |
| W Promotional | 7 | 0 |

The combined count difference is 228.

Because extracted identifiers reconcile with the source catalogue, these discrepancies are treated as source metadata limitations rather than confirmed extraction failures.

Actual listed card counts are used for portfolio analysis.

| Reconciliation Metric | Result |
|---|---:|
| Total expansions | 221 |
| Reconciled expansions | 215 |
| Expansions with count discrepancies | 6 |
| Expansions with listed cards | 217 |
| Expansions without listed cards | 4 |

### 3.4 Release Date Reliability

Potential placeholder release dates are flagged using conservative screening criteria.

Release dates are excluded from primary historical analyses when they are missing, precede 1998 or fall on January 1 under the implemented quality screening rule.

The Miscellaneous Promos set contains a source release date of January 1, 1996. This date is retained but excluded from primary historical release analysis pending verification.

The screening rule is an analytical safeguard and does not establish that every excluded date is incorrect.

Set release dates are proxies for catalogue release timing and may not represent individual card release dates.

This limitation is particularly relevant to promotional collections that accumulate cards over extended periods.

### 3.5 Category-Specific Attributes

Some Trainer and Energy cards contain HP, stage or retreat cost attributes.

These may reflect historical gameplay mechanics, source conventions or placeholders. Original values are preserved.

Primary Pokémon gameplay attribute analysis is restricted to Pokémon-category cards.

## 4. Standardization Rules

Metadata standardization is implemented through SQL views rather than destructive updates to source tables.

| Attribute | Treatment |
|---|---|
| Card category | Standardized display labels |
| Rarity | Explicit capitalization normalization |
| Evolution stage | Consistent Stage 1 and Stage 2 labels |
| Illustrator | Consolidation of identified case-only naming variations |
| Regulation mark | Uppercase normalization; literal None converted to analytical NULL |
| Missing values | Preserved as NULL |
| Physical and digital products | Analyzed separately |
| Original source values | Preserved |

Historically distinct rarity and gameplay classifications are retained unless equivalence can be established.

Pricing transformation is performed separately through reproducible Python processing.

Original Cardmarket JSON files remain unchanged.

## 5. Product Segmentation

The project uses eight analytical product segments.

| Segment | Sets | Cards |
|---|---:|---:|
| Other physical expansions | 148 | 19,180 |
| Physical promotional | 11 | 1,352 |
| Trainer and starter products | 22 | 548 |
| POP collections | 10 | 193 |
| McDonald's collections | 12 | 166 |
| Specialty collections | 3 | 0 |
| Digital expansions | 14 | 2,380 |
| Digital promotional | 1 | 100 |
| Total | 221 | 23,919 |

These segments are analytical classifications derived from source metadata, not official corporate product classifications.

Promotional rarity and promotional set-name membership are retained as separate attributes.

Primary expansion strategy comparisons distinguish standard expansion collections from promotional, trainer, starter and specialty products.

## 6. Aggregation Grain and Join Fan-Out

Directly joining multiple one-to-many card relationships can inflate card counts.

During metadata validation, an unrestricted join across physical card relationships produced 36,117 joined rows for 21,439 distinct physical cards.

| Metric | Result |
|---|---:|
| Distinct physical cards | 21,439 |
| Joined rows | 36,117 |
| Excess joined rows | 14,678 |
| Potential row inflation | 68.46% |

To mitigate this risk, card-species, card-type and variant relationships are independently pre-aggregated before joining them to the card dimension.

Pricing observations introduce an additional one-to-many relationship because one catalogue card may correspond to multiple marketplace products, each containing multiple pricing metrics.

Pricing must therefore be aggregated to the intended marketplace-product or card-level grain before integration with other analytical datasets.

### 6.1 Regular Analytical Views

Eight reusable analytical views are maintained in the `analytics` schema.

| View | Grain | Rows |
|---|---|---:|
| `vw_card_portfolio` | One row per card | 23,919 |
| `vw_expansion_portfolio` | One row per expansion | 221 |
| `vw_character_relationships` | One row per card-species pair | 20,286 |
| `vw_pokemon_representation` | One row per species | 1,025 |
| `vw_illustrator_portfolio` | One row per illustrator-format pair | 619 |
| `vw_variant_portfolio` | One row per documented variant | 30,957 |
| `vw_marketplace_pricing` | One row per marketplace product and pricing snapshot | 18,398 |
| `vw_card_pricing` | One row per physical catalogue card | 21,439 |

The original metadata views passed uniqueness and row-count reconciliation checks.

Pricing views were separately reconciled against validated marketplace product and physical card populations.

### 6.2 Aggregation Principles

- Use distinct card identifiers when counting unique catalogue cards.
- Use marketplace product identifiers when analyzing marketplace product populations.
- Use fractional attribution when aggregating multi-species character representation.
- Aggregate normalized pricing observations before combining them with metadata.
- Do not sum independently calculated group medians.
- Do not interpret joined row counts as unique card counts.
- Maintain explicit denominators for coverage, concentration and representation metrics.

## 7. Fractional Character Attribution

Cards associated with multiple Pokémon species are evaluated using two complementary metrics.

**Full representation count:** Each associated species receives one representation count.

**Fractional attribution:** Each associated species receives a weight equal to one divided by the number of species associated with the card.

Fractional attribution prevents multi-species cards from inflating aggregate character concentration metrics.

| Format | Species Relationships | Unique Mapped Cards | Fractional Total |
|---|---:|---:|---:|
| Physical | 17,999 | 17,857 | 17,857 |
| Digital | 2,283 | 2,283 | 2,283 |

Both formats passed fractional attribution reconciliation.

Primary character analysis is restricted to Pokémon-category cards.

The complete card-species relationship table also contains four relationships associated with a non-Pokémon-category card. These relationships are retained in the source model but excluded from primary character representation calculations.

## 8. Character Representation Coverage

The analytical dataset contains mapped physical card representation for all 1,025 Pokémon species.

Digital card representation covers 856 species, or 83.51% of the species catalogue.

| Metric | Physical | Digital |
|---|---:|---:|
| Represented Pokémon species | 1,025 | 856 |
| Species coverage | 100.00% | 83.51% |
| Species without observed representation | 0 | 169 |

The remaining 169 species constitute an observed digital catalogue representation gap within the extracted dataset.

Representation gaps are potential areas for further product research, not evidence of unmet consumer demand.

The absence of a species from the extracted digital catalogue does not independently establish its absence from every available digital product or subsequent release.

## 9. Marketplace Pricing Source Quality

### 9.1 Source Population

Pricing is obtained directly from Cardmarket's official Pokémon Singles product catalogue and price guide.

| Source Metric | Result |
|---|---:|
| Pokémon Single product records | 76,067 |
| Total price guide records | 81,299 |
| Pokémon Single price guide records | 76,065 |
| Duplicate product identifier rows | 0 |
| Duplicate price identifier rows | 0 |

The price guide includes categories outside the Pokémon Single population.

Only category 51 is eligible for the integrated pricing dataset.

### 9.2 Source Snapshot

| Attribute | Value |
|---|---|
| Marketplace | Cardmarket |
| Currency | EUR |
| Product catalogue timestamp | 2026-12-05T11:53:05+01:00 |
| Price guide timestamp | 2026-12-05T00:53:12+01:00 |
| Price guide timestamp in UTC | 2026-12-04T23:53:12Z |

The product catalogue and price guide have different source creation timestamps.

The pricing analysis represents one price guide snapshot, not a historical transaction dataset.

## 10. Marketplace Identifier Matching

### 10.1 Identifier Extraction

Marketplace identifiers are extracted from explicit TCGdex card-level, variant-level and expansion-level source definitions.

| Extraction Metric | Result |
|---|---:|
| TCGdex catalogue cards | 23,919 |
| Extracted marketplace mapping records | 31,616 |
| Unique card-product pairs | 22,724 |
| Unique referenced marketplace products | 21,880 |
| Physical cards with marketplace identifiers | 20,630 |
| Physical identifier coverage | 96.23% |
| Digital cards with marketplace identifiers | 0 |
| Identifier extraction failures | 0 |

The difference between mapping records and unique card-product pairs reflects repeated references to marketplace products across documented variant definitions.

### 10.2 Ambiguous Marketplace Identifiers

A marketplace product identifier is considered ambiguous when it is associated with multiple distinct TCGdex catalogue cards.

| Metric | Result |
|---|---:|
| Shared marketplace identifiers | 747 |
| Catalogue cards affected | 1,591 |

Ambiguous product identifiers are excluded from the validated pricing population.

A card affected by an ambiguous identifier may remain eligible if another independently validated marketplace product is available.

This prevents the same marketplace product from being attributed to multiple catalogue cards.

### 10.3 Name Matching

Cardmarket product names are compared against normalized TCGdex card names.

Normalization includes:

- Case normalization.
- Unicode normalization.
- Removal of bracketed marketplace descriptors.
- Removal of numeric level annotations.
- Limited documented spelling normalization.
- Removal of non-alphanumeric characters.

Meaningful identity distinctions are retained where possible.

The normalization procedure increased the number of unambiguous, name-matched cards with positive pricing from 17,710 to 18,694.

| Name Matching Metric | Before Refinement | After Refinement |
|---|---:|---:|
| Eligible cards | 17,710 | 18,694 |
| Physical catalogue coverage | 82.61% | 87.20% |

The refinement recovered 984 candidate cards, increasing coverage by approximately 4.59 percentage points.

Name matching is a supporting validation criterion and does not independently establish printing-level identity.

### 10.4 Expansion Matching

Cardmarket product expansion identifiers are compared against explicit expansion mappings documented in the TCGdex source database.

| Metric | Result |
|---|---:|
| Physical expansions | 206 |
| Physical expansions with marketplace expansion identifiers | 151 |
| Candidate cards before expansion validation | 18,694 |

Expansion validation results at the card-product pair grain:

| Expansion Validation Status | Pairs |
|---|---:|
| Match | 18,398 |
| Mismatch | 1,215 |
| Missing expansion mapping | 908 |
| Total evaluated pairs | 20,521 |

Only matching card-product pairs are retained.

Missing and inconsistent expansion mappings are excluded rather than resolved through unsupported assumptions.

Some excluded associations may represent legitimate promotional printings or alternative marketplace products. Exclusion indicates insufficient validation under the project methodology, not necessarily incorrect source data.

## 11. Pricing Coverage Reconciliation

The pricing validation process progressively narrows the candidate population to improve association reliability.

| Validation Stage | Physical Cards | Coverage |
|---|---:|---:|
| Complete physical catalogue | 21,439 | 100.00% |
| Cards with marketplace identifiers | 20,630 | 96.23% |
| Official marketplace product match | 20,629 | 96.22% |
| Positive standard or holo average | 20,603 | 96.10% |
| Unambiguous positive average | 19,107 | 89.12% |
| Unambiguous, name-matched positive average | 18,694 | 87.20% |
| Final expansion-validated pricing | 17,696 | 82.54% |

The final validation procedure retains 17,696 distinct physical cards associated with 18,398 validated marketplace products.

A total of 3,743 physical cards do not have validated pricing under the implemented methodology.

### 11.1 Final Benchmark Availability

| Benchmark | Cards |
|---|---:|
| Validated pricing | 17,696 |
| Standard pricing benchmark | 17,691 |
| Holo pricing benchmark | 11,091 |
| Without validated pricing | 3,743 |

Standard and holo pricing populations overlap.

The complete physical catalogue remains the denominator for pricing coverage calculations.

Digital cards are excluded from physical marketplace pricing coverage.

### 11.2 Coverage and Selection Bias

Pricing coverage is not uniformly distributed across product series, historical periods or product segments.

The matching methodology may disproportionately exclude:

- Older expansions.
- Promotional printings.
- Trainer and starter products.
- Products with incomplete marketplace mappings.
- Products with inconsistent source naming conventions.
- Alternative printings associated with different marketplace expansions.

Pricing findings describe the validated analytical population and should not automatically be generalized to the complete physical catalogue.

Coverage should accompany valuation comparisons wherever relevant.

## 12. Pricing Transformation and Reconciliation

### 12.1 Normalized Pricing Observations

The Cardmarket price guide contains six pricing metrics across two source pricing field groups.

The transformation converts these fields into individual normalized pricing observations.

| Pricing Metric | Positive Observations |
|---|---:|
| avg | 29,486 |
| low | 30,078 |
| trend | 32,788 |
| avg1 | 32,788 |
| avg7 | 32,788 |
| avg30 | 32,788 |
| Total | 190,716 |

### 12.2 Marketplace Pricing Field Groups

| Field Group | Positive Observations |
|---|---:|
| Standard | 110,280 |
| Holo | 80,436 |
| Total | 190,716 |

The standard and holo classifications describe marketplace source pricing field groups.

They do not independently establish verified physical printing treatments.

### 12.3 Missing and Zero Values

| Exclusion Reason | Source Values |
|---|---:|
| Missing | 26,052 |
| Zero | 4,008 |
| Total excluded | 30,060 |

The transformation reconciles the complete eligible source field population.

| Reconciliation Metric | Result |
|---|---:|
| Validated marketplace products | 18,398 |
| Potential pricing fields per product | 12 |
| Total potential pricing observations | 220,776 |
| Retained positive observations | 190,716 |
| Excluded missing or zero observations | 30,060 |
| Unexplained observation difference | 0 |

Missing prices are not replaced with zero.

Zero-valued source observations are excluded from positive pricing benchmarks.

### 12.4 Pricing Database Load

The pricing integration was loaded through a transactional PostgreSQL process.

| Target Table | Expected Records | Loaded Records |
|---|---:|---:|
| `dim_marketplace_products` | 18,398 | 18,398 |
| `bridge_card_marketplace` | 18,398 | 18,398 |
| `fact_card_prices` | 190,716 | 190,716 |
| Total | 227,512 | 227,512 |

The database load also reconciled the distinct priced card population of 17,696.

All reported load reconciliation checks passed, and the transaction committed successfully.

The recorded total pricing load runtime was 14.66 seconds.

This runtime describes the observed execution environment and is not a universal performance guarantee.

## 13. Pricing Benchmark Methodology

### 13.1 Marketplace Product-Level Analysis

Marketplace product-level analysis preserves individual validated marketplace product identities.

The primary pricing metric is the positive Cardmarket `avg` field.

The corresponding `avg-holo` field is retained separately.

Product-level analysis is used for paired pricing comparisons and relative pricing-window signals.

### 13.2 Card-Level Analysis

Card-level standard pricing benchmarks are calculated as the median of available positive standard average pricing observations across validated marketplace products associated with each card.

Holo pricing benchmarks are calculated independently using available positive holo average observations.

The median reduces sensitivity to extreme marketplace product values and prevents cards with multiple associated marketplace products from receiving disproportionate weight in card-level portfolio analysis.

However, a median across multiple marketplace products does not eliminate differences between collectible printings.

### 13.3 Pricing Tier Segmentation

The card-level standard benchmark determines the analytical pricing tier.

| Tier | Benchmark Range |
|---|---|
| Unavailable | Missing benchmark |
| Under EUR 1 | Below €1 |
| EUR 1-4.99 | €1 to below €5 |
| EUR 5-19.99 | €5 to below €20 |
| EUR 20-99.99 | €20 to below €100 |
| EUR 100+ | €100 and above |

These boundaries are analyst-defined descriptive categories rather than official Cardmarket or Pokémon product classifications.

### 13.4 Paired Pricing Comparisons

Paired pricing comparisons use marketplace products with both positive standard and holo average fields.

The paired ratio is calculated within the same marketplace product.

Group-level analysis uses the median of individual paired ratios.

These comparisons do not establish a causal foil premium because printing treatment, language, condition and transaction characteristics are not fully controlled.

### 13.5 Relative Pricing Window Comparisons

The `avg7` and `avg30` source fields are compared using relative percentage differences.

Both values originate from the same pricing snapshot.

The comparison is descriptive and does not constitute a historical price series, realized return calculation or forecasting model.

Detailed metric definitions and analytical eligibility rules are maintained in `docs/PRICING_DATA_CONTRACT.md`.

## 14. Advanced Analytical Methodology

The business analysis layer contains eight SQL modules and 40 business-focused analytical queries.

| Module | Primary Analytical Focus |
|---|---|
| Executive portfolio overview | Portfolio composition and concentration |
| Historical release strategy | Release growth, cadence and historical comparisons |
| Expansion size benchmarking | Distribution analysis and product size benchmarking |
| Character representation | Fractional attribution and representation concentration |
| Character assortment opportunities | Opportunity segmentation and scenario-based prioritization |
| Rarity and variant strategy | Rarity diversity and variant documentation |
| Illustrator and promotional strategy | Creative concentration and specialization |
| Commercial pricing intelligence | Valuation benchmarks and marketplace pricing differentiation |

### 14.1 Concentration Measures

The project uses cumulative portfolio shares, Pareto analysis, Herfindahl-Hirschman Index and Gini coefficients to describe catalogue concentration.

Concentration metrics are calculated using explicitly defined populations and denominators.

Catalogue concentration must not be interpreted as sales concentration or market concentration.

### 14.2 Representation Indices

Representation indices compare an observed catalogue share against an applicable reference share.

Examples include:

- Generation representation relative to the species catalogue.
- Digital character representation relative to physical character representation.
- Promotional character representation relative to expansion representation.
- Illustrator category specialization relative to overall category composition.

An index above 1 indicates relative overrepresentation.

An index below 1 indicates relative underrepresentation.

Representation indices do not establish commercial performance or consumer preference.

### 14.3 Distribution and Diversity Measures

The project incorporates:

- Median and percentile benchmarks.
- Standard deviation.
- Interquartile range.
- Interquartile range-based outlier screening.
- Shannon entropy.
- Effective category counts.
- Normalized diversity measures.

These techniques support descriptive comparisons across heterogeneous product portfolios.

Comparisons must account for differences in product format, sample size, historical period and source classification systems.

### 14.4 Character Opportunity Scoring

The character assortment opportunity model prioritizes eligible species using three catalogue-based dimensions:

- Recent physical representation.
- Recent physical expansion breadth.
- Historical physical representation.

The base model uses the following analyst-selected weights:

| Scoring Component | Weight |
|---|---:|
| Recent physical representation | 50% |
| Recent expansion breadth | 30% |
| Historical physical representation | 20% |

Percentile-based component scores are combined into a weighted opportunity score.

Alternative weighting scenarios evaluate the sensitivity of candidate rankings.

| Scenario | Recent Representation | Expansion Breadth | Historical Representation |
|---|---:|---:|---:|
| Base | 50% | 30% | 20% |
| Recency-focused | 70% | 20% | 10% |
| Breadth-focused | 30% | 60% | 10% |
| Legacy-focused | 30% | 20% | 50% |

These weights are exploratory analytical assumptions.

The scoring model is not trained against sales, engagement, consumer demand or product launch outcomes.

Recent representation and expansion breadth may be correlated.

The model supports research prioritization rather than definitive product launch recommendations.

### 14.5 Analytical Eligibility and Sample Thresholds

Individual analytical queries incorporate eligibility filters based on factors such as:

- Product format and segment.
- Release date reliability.
- Complete calendar-year comparison periods.
- Catalogue count reconciliation.
- Variant documentation coverage.
- Available positive pricing.
- Minimum group sizes.

Minimum sample thresholds are descriptive reporting safeguards rather than statistical significance tests.

The exact filters and thresholds are maintained in the corresponding SQL analysis scripts.

## 15. Materialized Dashboard Architecture

The original regular analytical views provide reusable business logic but may repeatedly execute expensive joins and aggregations.

During pricing analysis and dashboard preparation, some queries experienced extended execution times.

The dashboard architecture was subsequently redesigned to use indexed PostgreSQL materialized views.

### 15.1 Dashboard Dataset Reconciliation

| Materialized View | Records |
|---|---:|
| `dashboard.mv_card_portfolio` | 23,919 |
| `dashboard.mv_expansion_portfolio` | 221 |
| `dashboard.mv_character_relationships` | 20,286 |
| `dashboard.mv_pokemon_representation` | 1,025 |
| `dashboard.mv_illustrator_portfolio` | 619 |
| `dashboard.mv_variant_portfolio` | 30,957 |
| `dashboard.mv_marketplace_pricing` | 18,398 |
| `dashboard.mv_card_pricing` | 21,439 |
| Total records across eight materialized views (excluding supplementary model tables) | 116,864 |

All eight materialized dashboard datasets reconciled against their expected record counts.

The derived dashboard record count includes multiple analytical grains and must not be interpreted as a count of unique products.

### 15.2 Pricing View Optimization

The optimized pricing architecture reuses precomputed metadata and marketplace pricing datasets.

The dependency sequence is:

1. Card portfolio materialized view.
2. Marketplace pricing materialized view.
3. Card pricing materialized view.

This approach avoids repeatedly evaluating expensive underlying analytical dependencies during dashboard queries.

Indexes support uniqueness and relevant lookup operations.

PostgreSQL planner statistics are updated using `ANALYZE`.

### 15.3 Marketplace Pricing View Reconciliation

| Metric | Expected | Actual |
|---|---:|---:|
| Marketplace product rows | 18,398 | 18,398 |
| Distinct cards | 17,696 | 17,696 |
| Standard priced product rows | 18,366 | 18,366 |
| Holo priced product rows | 11,120 | 11,120 |

### 15.4 Card Pricing View Reconciliation

| Metric | Expected | Confirmed |
|---|---:|---:|
| Physical catalogue rows | 21,439 | 21,439 |
| Distinct physical cards | 21,439 | 21,439 |
| Validated priced cards | 17,696 | 17,696 |
| Standard priced cards | 17,691 | 17,691 |
| Holo priced cards | 11,091 | 11,091 |

Unpriced physical cards remain in the materialized card pricing dataset to support accurate coverage calculations.

### 15.5 Reproducibility

The consolidated dashboard creation script is maintained in:

`sql/views/03_create_dashboard_views.sql`

The script contains the optimized materialized view definitions, index creation statements, planner statistics updates and refresh guidance.

Materialized views must be refreshed in dependency order when underlying data changes.

The consolidated script has not yet been independently tested through a complete fresh-database rebuild.

Row-count reconciliation establishes population consistency but does not independently establish complete value-level equivalence between regular and materialized views.

## 16. Query Performance Verification

A PostgreSQL execution plan benchmark was performed against the materialized card pricing dataset using `EXPLAIN (ANALYZE, BUFFERS)`.

The benchmark grouped physical cards by product series and calculated catalogue counts, available standard pricing counts and median standard pricing benchmarks.

### 16.1 Reported Benchmark Results

| Performance Metric | Result |
|---|---:|
| Input records | 21,439 |
| Output product series | 20 |
| Planning time | 0.253 ms |
| Execution time | 27.421 ms |
| Shared buffer hits | 704 |
| Shared buffer reads reported | 0 |
| Sorting method | Quicksort |
| Sorting memory | 1,515 kB |

The reported execution plan used a sequential scan, in-memory sorting and grouped aggregation.

The estimated and actual input and output row counts matched.

### 16.2 Performance Interpretation

The measured execution time demonstrates efficient retrieval and aggregation for the tested materialized dataset under the observed execution conditions.

The benchmark used cached shared buffers.

An identical before-and-after benchmark against the original regular analytical view was not performed.

Consequently:

- No specific percentage performance improvement is claimed.
- The benchmark does not establish universal sub-30-millisecond query execution.
- PostgreSQL execution time does not include Power BI rendering or network transfer time.
- Materialized view creation and refresh costs are separate from query execution costs.

The optimization demonstrates the architectural trade-off between precomputation, storage requirements, refresh requirements and interactive query performance.

## 17. Analytical Limitations

### 17.1 Catalogue and Product Limitations

- Catalogue counts measure documented card records, not units sold.
- Character representation does not directly measure popularity or consumer demand.
- Product release dates do not necessarily represent individual card release dates.
- Missing documentation does not establish the absence of an attribute or variant.
- Illustrator attribution measures documented card credits, not workload, compensation or productivity.
- Physical and digital product formats have different gameplay and rarity systems.
- Product segmentation is based on available source metadata.
- The 2026 calendar year is incomplete at the time of extraction.
- Physical and digital catalogues have different historical observation periods.

### 17.2 Marketplace Pricing Limitations

- Secondary-market prices do not represent official retail pricing, company revenue or realized sales.
- Pricing coverage is incomplete and varies across product groups.
- Conservative matching rules may introduce selection bias.
- Marketplace pricing fields do not consistently identify card condition, language or grading status.
- Multiple marketplace products may represent different collectible printings.
- Card-level median benchmarks are not transaction-weighted market prices.
- Standard and holo field groups do not independently establish verified printing treatments.
- Detailed marketplace metric calculation conventions remain subject to verification.
- The pricing dataset represents one marketplace and one currency.
- The pricing dataset contains one source snapshot rather than a historical time series.
- Relative pricing-window differences do not establish historical returns or future price movements.

### 17.3 Analytical Model Limitations

- Opportunity scores use analyst-selected weights.
- Scenario rankings measure sensitivity to weighting assumptions rather than forecast accuracy.
- Representation and concentration indices describe catalogue composition.
- Valuation differences do not establish causal relationships.
- Minimum sample thresholds do not establish statistical significance.
- Business recommendations require additional commercial evidence before operational implementation.

### 17.4 Performance and Reproducibility Limitations

- The reported query benchmark applies to one tested query and execution environment.
- Materialized views require explicit refreshing.
- A full fresh-database reproducibility test was not performed.
- Complete value-level equivalence between regular and materialized views has not been independently established.

## 18. Analytical Readiness

| Component | Status |
|---|---|
| Metadata extraction | Completed |
| Metadata transformation | Completed |
| Automated metadata validation | Completed |
| Relational database creation | Completed |
| Metadata database loading | Completed |
| Metadata analytical integrity validation | Completed |
| Metadata analytical views | Completed |
| Marketplace pricing source acquisition | Completed |
| Marketplace identifier validation | Completed |
| Pricing transformation | Completed |
| Pricing database loading | Completed |
| Pricing record reconciliation | Completed |
| Pricing analytical views | Completed |
| Advanced business SQL analysis | Completed |
| Dashboard materialized views | Completed |
| Dashboard record-count reconciliation | Completed |
| Benchmark query performance verification | Completed |
| Consolidated dashboard SQL script | Saved; fresh rebuild deferred |
| Power BI data model | Completed |
| Dashboard KPI implementation | Completed |
| Final business recommendations | Completed |
| Portfolio documentation and dashboard previews | Completed |

The integrated metadata and marketplace pricing pipeline supports the completed five-page Power BI report. Metadata audits were rerun on December 7, 2026 (50/50 checks passed); full database reconstruction and exhaustive value-level equivalence testing were deferred.

Original source data remains unchanged.

Analytical standardization, matching, transformation and aggregation procedures are maintained through reproducible Python and SQL scripts.

Source governance decisions are documented in `DATA_SOURCES.md`.

Detailed pricing definitions are maintained in `docs/PRICING_DATA_CONTRACT.md`.

Business findings and strategic interpretations are maintained in `docs/BUSINESS_INSIGHTS.md`.