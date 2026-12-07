# Pokéfolio — Strategic Business Insights & Recommendations

## 1. Portfolio and Product Strategy

**Business objective:** Evaluate catalogue evolution, product portfolio structure, release cadence and expansion complexity to identify opportunities for more informed product planning.

### 1.1. Physical Catalogue Growth Is Driven by Both Release Frequency and Expansion Size

**Key findings**

| Metric | 1999 | 2025 | Change |
|---|---:|---:|---:|
| Physical catalogue additions | 281 | 1,412 | +402.49% |
| Populated physical set releases | 4 | 9 | +125.00% |
| Average cards per release | 70.25 | 156.89 | +123.33% |

Additional findings:

- Physical catalogue additions peaked at 1,769 cards in 2023 within the completed years analyzed.
- Annual catalogue additions increased by 14.80% between 2024 and 2025.
- The three-year rolling average reached approximately 1,470 cards in 2025.

**Business implication**

Long-term catalogue expansion reflects both more frequent releases and larger average release sizes. This combination may increase operational complexity across product development, artwork coordination, production planning and distribution.

**Strategic recommendation**

Develop a release planning scorecard that monitors release frequency, average expansion size, rolling annual catalogue additions and deviations from historical series benchmarks.

**Further validation required**

Production capacity, manufacturing lead times, development costs, inventory levels and sell-through data would be required to determine whether catalogue growth creates operational constraints or improves commercial performance.

### 1.2. Physical and Digital Products Require Distinct Portfolio Benchmarks

**Key findings**

| Metric | Physical | Digital |
|---|---:|---:|
| Catalogue cards | 21,439 | 2,480 |
| Catalogue share | 89.63% | 10.37% |
| Populated sets | 202 | 15 |
| Average cards per populated set | 106.13 | 165.33 |

A more comparable analysis restricted to main expansions produces the following results:

| Year | Physical average expansion size | Digital average expansion size |
|---|---:|---:|
| 2024 | 202.50 | 186.00 |
| 2025 | 161.63 | 164.29 |

**Business implication**

The aggregate digital catalogue has a substantially larger average set size. However, restricting the comparison to main expansions within comparable years reveals a much smaller difference.

This demonstrates how product mix and historical coverage can influence portfolio-level comparisons.

**Strategic recommendation**

Establish format-specific and product-segment-specific benchmarks rather than applying a single expansion size target across the entire ecosystem.

Use comparable release periods and product classifications when evaluating physical and digital portfolio development.

**Further validation required**

Digital engagement, development resources, monetization mechanics and physical production economics would be needed to determine the optimal expansion size for each format.

The digital catalogue's shorter observed history, including its late-2024 launch, limits direct historical comparisons.

### 1.3. Main Physical Expansions Dominate the Observed Product Portfolio

**Key findings**

| Product segment | Catalogue cards |
|---|---:|
| Other physical expansions | 19,180 |
| Digital expansions | 2,380 |
| Physical promotional | 1,352 |
| Trainer and starter products | 548 |
| POP collections | 193 |
| McDonald's collections | 166 |
| Digital promotional | 100 |
| **Total** | **23,919** |

Other physical expansions account for 80.19% of the combined catalogue.

The three largest product series — Scarlet & Violet, Sword & Shield, and Sun & Moon — collectively account for approximately 43.02% of all catalogue cards.

**Business implication**

The observed portfolio is structurally concentrated in main physical expansions, while promotional collections, starter products and digital releases serve as differentiated product segments.

Catalogue concentration provides a useful indicator of assortment structure, but it does not establish revenue concentration or financial dependency.

**Strategic recommendation**

Maintain separate planning and performance frameworks for core expansions, promotional products, introductory products and digital releases.

Assess each segment according to its intended commercial role rather than catalogue size alone.

**Further validation required**

Segment-level revenue, profitability, customer acquisition, retention and distribution performance would be necessary to evaluate the commercial contribution of each product segment.

### 1.4. Expansion Size Varies Substantially Across Product Series

**Key findings**

Scarlet & Violet contains 3,698 catalogue cards across 19 populated sets, compared with 3,675 cards across 26 populated Sword & Shield sets.

The two series have similar total catalogue sizes but different average set sizes:

| Series | Average cards per populated set |
|---|---:|
| Scarlet & Violet | 194.63 |
| Sword & Shield | 141.35 |

Scarlet & Violet's average populated set is approximately 37.7% larger.

**Business implication**

Similar overall catalogue volumes can be achieved through different combinations of release frequency and assortment depth.

Evaluating total card counts alone may therefore conceal meaningful differences in product development and release planning approaches.

**Strategic recommendation**

Benchmark future expansion plans against multiple historical series, incorporating release cadence, assortment depth and product segment composition.

Use scenario analysis to evaluate the operational implications of fewer larger releases versus more frequent smaller releases.

**Further validation required**

Series lifecycle duration, production economics, consumer purchasing behaviour and retailer inventory performance must be incorporated before recommending a specific release model.

### Analytical Techniques Demonstrated

- Conditional aggregation and portfolio segmentation.
- Common table expressions.
- Window functions and rolling averages.
- Year-over-year growth calculations.
- Historical release cadence analysis.
- Comparative expansion size benchmarking.
- Portfolio concentration analysis.
- Interactive Power BI cross-filtering.

### Supporting Analytical Assets

- `sql/analysis/01_executive_portfolio_overview.sql`
- `sql/analysis/02_historical_release_strategy.sql`
- `sql/analysis/03_expansion_size_benchmarking.sql`
- Power BI Page 01 — The Big Picture
- Power BI Page 02 — The Evolution

### Interpretation Boundary

All findings describe the observed catalogue and its documented release structure. Catalogue additions represent distinct card records, not manufacturing quantities, units sold or revenue growth. Recommendations are proposed analytical applications requiring additional commercial and operational evidence.


---

## 2. Character Intelligence and Assortment Opportunities

**Business objective:** Evaluate character representation across physical and digital product formats, identify structural assortment gaps and develop a quantitative framework for prioritizing potential character opportunities.

### 2.1. Physical and Digital Character Coverage Differs Substantially

**Key findings**

| Metric | Physical | Digital |
|---|---:|---:|
| Represented Pokémon species | 1,025 | 856 |
| Species coverage | 100.00% | 83.51% |
| Unrepresented species | 0 | 169 |

Within the observed catalogue, 169 Pokémon species are represented physically but remain unrepresented digitally.

**Business implication**

The physical catalogue provides a broad reference universe for evaluating digital assortment development. Differences in character coverage create opportunities to investigate whether additional species could support future digital expansions.

However, complete species coverage is not necessarily an optimal commercial objective. Character selection may also reflect gameplay requirements, thematic relevance and product development priorities.

**Strategic recommendation**

Establish a cross-format character coverage scorecard to monitor assortment gaps, newly introduced species and representation across Pokémon generations.

Use the physical catalogue as a reference for identifying potential digital assortment candidates rather than treating every missing species as an unmet commercial need.

**Further validation required**

Player engagement, character popularity, gameplay balance, licensing considerations and digital development roadmaps would be required to evaluate the commercial relevance of individual assortment gaps.

### 2.2. Character Positioning Differs Across Product Formats

**Key findings**

Character representation was calculated using fractional card weights to prevent cards featuring multiple Pokémon species from being counted more than once in aggregate representation analysis.

Selected character representation shares are shown below:

| Pokémon | Physical representation share | Digital representation share |
|---|---:|---:|
| Pikachu | 1.2723% | 0.7008% |
| Charizard | 0.6020% | 0.5694% |
| Eevee | 0.4984% | 0.7446% |
| Tinkaton | 0.0504% | 0.2190% |

Pikachu has a substantially greater relative presence in the physical catalogue, while Eevee and Tinkaton demonstrate stronger relative representation in the digital catalogue.

Tinkaton's digital representation share is approximately 4.35 times its physical representation share.

**Business implication**

Character positioning is not uniform across product formats. Relative representation analysis reveals differences that absolute card counts alone would obscure, particularly given the substantially different catalogue sizes.

These differences may reflect distinct product themes, gameplay mechanics, development priorities and character selection strategies.

**Strategic recommendation**

Develop a cross-format character positioning matrix to distinguish characters with stronger physical representation, stronger digital representation and relatively balanced representation.

Use this framework to support character portfolio reviews and identify candidates for cross-format promotional or assortment initiatives.

**Further validation required**

Representation share should be compared with independent measures of character popularity, player engagement, purchasing behaviour and campaign performance before making commercial investment decisions.

### 2.3. Digital Assortment Gaps Are Concentrated Across Specific Generations

**Key findings**

| Generation | Species absent from the observed digital catalogue |
|---|---:|
| VIII | 45 |
| III | 38 |
| IX | 38 |
| V | 32 |
| VI | 11 |
| IV | 5 |
| **Total** | **169** |

Generations VIII, III and IX collectively account for 121 of the 169 identified assortment gaps, representing approximately 71.60% of the total.

The generation representation index further highlights differences between each generation's share of the species universe and its share of the card catalogue.

An index of 1.00 represents proportional representation. Values above 1.00 indicate above-proportional representation, while values below 1.00 indicate below-proportional representation.

**Business implication**

Digital assortment gaps are unevenly distributed across generations. This concentration provides a more focused starting point for character assortment exploration than evaluating all 169 missing species independently.

The representation index also provides a normalized benchmark for comparing generations with different numbers of Pokémon species.

**Strategic recommendation**

Prioritize Generations VIII, III and IX for exploratory assortment reviews, while maintaining generation-level representation monitoring across the entire digital portfolio.

Consider generation-themed expansion concepts and cross-format character introductions as hypotheses for further product research.

**Further validation required**

Generation-level consumer preferences, nostalgia effects, gameplay requirements and upcoming franchise initiatives should be evaluated before selecting expansion themes.

Below-proportional representation does not independently establish insufficient supply or unmet demand.

### 2.4. Weighted Opportunity Scoring Enables Structured Character Prioritization

**Analytical framework**

A character opportunity scoring model was developed to prioritize Pokémon species that:

- Are absent from the observed digital catalogue.
- Have documented representation within recent physical expansions released during 2024–2025.
- Have documented historical physical representation.

Eligible candidates were evaluated using three percentile-based components:

| Scoring component | Weight | Analytical purpose |
|---|---:|---|
| Recent fractional physical card representation | 50% | Capture recent catalogue relevance |
| Recent distinct physical expansion count | 30% | Capture breadth of recent representation |
| Historical fractional physical card representation | 20% | Capture established catalogue presence |

Each component was normalized using the SQL CUME_DIST window function before calculating a weighted opportunity score on a 0–100 scale.

**Highest-ranked candidates**

| Rank | Pokémon | Generation | Opportunity score |
|---:|---|---|---:|
| 1 | Kyurem | V | 97.97 |
| 2 | Victini | V | 94.59 |
| 3 | Metagross | III | 91.50 |
| 4 | Noibat | VI | 90.53 |
| 5 | Duraludon | VIII | 90.30 |
| 6 | Noivern | VI | 90.00 |
| 7 | Terapagos | IX | 89.62 |

**Business implication**

The scoring framework converts a broad assortment gap into a structured and interpretable candidate shortlist.

Combining recent representation, expansion breadth and historical presence reduces reliance on a single catalogue metric and creates a repeatable approach to opportunity screening.

**Strategic recommendation**

Use the highest-ranked candidates as an initial shortlist for qualitative product evaluation, gameplay feasibility assessment and consumer research.

Refresh the scoring framework as new physical and digital expansions become available.

Conduct sensitivity analysis using alternative weighting scenarios to assess how prioritization changes when greater emphasis is placed on recent representation, expansion breadth or historical presence.

**Further validation required**

The scoring weights are analyst-defined rather than statistically estimated from commercial outcomes. The components may also be correlated.

The opportunity score is a relative prioritization index, not a probability of commercial success, demand forecast or revenue estimate.

Additional consumer, gameplay and commercial data would be necessary to validate the shortlisted opportunities.

### Analytical Techniques Demonstrated

- Many-to-many relationship modelling through bridge tables.
- Fractional attribution to prevent double counting.
- Conditional aggregation and cross-format benchmarking.
- Normalized representation indices.
- Character concentration analysis.
- Percentile-based feature normalization using CUME_DIST.
- Weighted multi-criteria opportunity scoring.
- Ranking using SQL window functions.
- Alternative weighting and sensitivity analysis.

### Supporting Analytical Assets

- `sql/analysis/04_character_representation.sql`
- `sql/analysis/05_character_assortment_opportunities.sql`
- Power BI Page 03 — Beyond the Pokédex

### Interpretation Boundary

Character representation measures catalogue presence rather than consumer popularity, demand or commercial performance. Digital assortment gaps reflect the extracted dataset and should not be interpreted as independently verified omissions from the live Pokémon TCG Pocket catalogue.

The opportunity scoring framework supports structured candidate screening and hypothesis generation. It does not establish that introducing a particular Pokémon species would increase engagement, sales or profitability.


---

## 3. Creative and Promotional Strategy

**Business objective:** Examine creative contributor participation, promotional product composition and documented card variant strategies to identify opportunities for creative resource planning and product differentiation.

### 3.1. Physical and Digital Formats Share a Substantial Creative Contributor Base

**Key findings**

The observed catalogue contains 415 distinct credited illustrator names, with illustrator information available for 97.02% of all cards.

| Illustrator participation | Distinct credited names | Share |
|---|---:|---:|
| Physical only | 206 | 49.64% |
| Both formats | 204 | 49.16% |
| Digital only | 5 | 1.20% |
| **Total** | **415** | **100.00%** |

Of the 209 credited illustrator names represented digitally, 204 are also represented physically, equivalent to approximately 97.61%.

Leading catalogue contributors include 5ban Graphics, Ken Sugimori, Mitsuhiro Arita, Kouki Saitou, Kagemaru Himeno and Masakazu Fukuda.

**Business implication**

The substantial overlap in credited illustrators indicates continuity in creative representation across physical and digital formats.

This provides a starting point for investigating cross-format creative coordination, contributor diversification and opportunities to leverage established artistic identities.

However, catalogue credits do not distinguish newly commissioned artwork from reused illustrations and do not establish current contractual relationships.

**Strategic recommendation**

Develop a creative contributor scorecard that monitors:

- Contributor representation across product formats.
- Concentration of catalogue contributions.
- Contributor participation across product series and card categories.
- Opportunities for creative diversification and cross-format coordination.

Use the framework to support creative portfolio reviews rather than treating historical contribution counts as measures of current contributor capacity.

**Further validation required**

Commissioning records, artwork reuse information, contractual arrangements, production schedules, creative costs and contributor availability would be required to evaluate resource allocation and dependency risks.

### 3.2. Promotional Assortments Are Predominantly Character-Focused

**Key findings**

The observed catalogue contains 1,452 promotional cards, representing approximately 6.07% of all catalogue cards.

| Card category | Physical promotional | Digital promotional |
|---|---:|---:|
| Pokémon | 1,283 | 92 |
| Trainer | 69 | 8 |
| Energy | 0 | 0 |
| **Total** | **1,352** | **100** |

Pokémon cards account for 94.90% of the physical promotional catalogue and 92.00% of the digital promotional catalogue.

**Business implication**

Both formats demonstrate a strong emphasis on character-focused promotional content.

This consistent assortment structure provides a useful reference for evaluating how character representation is incorporated into promotional product planning.

The absence of Energy cards within these classified promotional segments also highlights a distinct difference between promotional assortment composition and the broader physical catalogue.

**Strategic recommendation**

Establish a promotional assortment benchmarking framework that compares character representation within promotional collections against representation within main expansions.

Use the framework to identify characters with disproportionately high or low promotional representation and generate hypotheses for future campaigns, partnerships and themed releases.

Evaluate promotional opportunities using both character relevance and campaign-specific commercial objectives.

**Further validation required**

Campaign expenditure, distribution volumes, redemption rates, customer acquisition, engagement and incremental sales data would be necessary to evaluate promotional effectiveness.

Promotional card counts alone do not establish campaign success or return on investment.

### 3.3. Documented Variant Strategies Differ Across Rarity Categories

**Key findings**

The physical catalogue contains 30,957 documented card variants across 16,669 cards with variant documentation.

Overall physical variant documentation coverage is 77.75%.

Within the six largest physical expansion rarity categories displayed in the Power BI report:

| Rarity | Catalogue cards | Cards with variant documentation | Average documented variants per documented card | Documentation coverage |
|---|---:|---:|---:|---:|
| Uncommon | 4,845 | 3,719 | 2.25 | 76.76% |
| Common | 5,477 | 4,406 | 2.15 | 80.45% |
| Rare | 3,802 | 2,826 | 2.09 | 74.33% |
| Holo Rare | 633 | 633 | 2.04 | 100.00% |
| Ultra Rare | 1,524 | 875 | 1.01 | 57.41% |
| Secret Rare | 604 | 340 | 1.01 | 56.29% |

Common and Uncommon cards demonstrate substantially greater documented variant depth per documented card than Ultra Rare and Secret Rare cards.

**Business implication**

Rarity and variant differentiation represent distinct dimensions of product assortment design.

Higher rarity does not necessarily correspond to a greater number of documented variants per card. Lower-rarity categories may provide additional differentiation through alternative finishes, stamps and other documented variant attributes.

However, differences in documentation coverage limit direct conclusions about actual variant availability.

**Strategic recommendation**

Maintain separate analytical measures for:

- Card rarity distribution.
- Documented variant depth.
- Variant documentation coverage.
- Variant composition by product series and expansion.

Use these measures to support assortment complexity reviews and investigate potential relationships between product differentiation, production requirements and secondary-market pricing.

Prioritize improvements in variant metadata coverage before drawing definitive comparisons between rarity categories.

**Further validation required**

Complete printing records, production quantities, manufacturing costs, finish-specific demand and inventory performance would be required to evaluate the commercial effectiveness of variant strategies.

Documented variant counts should not be interpreted as production volumes or definitive measures of printing availability.

### Analytical Techniques Demonstrated

- Cross-format contributor segmentation.
- Distinct-count aggregation.
- Contributor concentration analysis.
- Full outer joins for participation analysis.
- Location quotient analysis for contributor specialization.
- Promotional representation benchmarking.
- Conditional aggregation across rarity categories.
- Variant depth and documentation coverage analysis.
- Many-to-many relationship management.

### Supporting Analytical Assets

- `sql/analysis/06_rarity_and_variant_strategy.sql`
- `sql/analysis/07_illustrator_and_promotional_strategy.sql`
- Power BI Page 04 — The Art of the Game

### Interpretation Boundary

Illustrator analysis is based on distinct credited names rather than independently verified individual identities or active contractual relationships. Naming inconsistencies and artwork reuse may influence contributor-level results.

Promotional assortment analysis describes catalogue composition rather than marketing effectiveness.

Variant analysis reflects documented metadata, which is incomplete and varies across product series and rarity categories. Missing documentation must not be interpreted as evidence that a variant does not exist.


---

## 4. Commercial Pricing Intelligence

**Business objective:** Evaluate secondary-market price distributions, rarity-based pricing differentiation, product series benchmarks and marketplace pricing signals to support commercial intelligence and structured market monitoring.

**Pricing source:** Cardmarket public price guide, December 5, 2026 snapshot. All monetary values are expressed in EUR.

### 4.1. The Physical Catalogue Exhibits a Highly Right-Skewed Price Distribution

**Key findings**

| Pricing metric | Value |
|---|---:|
| Physical catalogue cards | 21,439 |
| Cards with validated marketplace pricing | 17,696 |
| Validated pricing coverage | 82.54% |
| Cards with standard pricing | 17,691 |
| Median standard price benchmark | €0.59 |
| Mean standard price benchmark | €13.42 |
| 90th percentile standard price benchmark | €18.48 |

The distribution of standard-priced cards demonstrates substantial variation in marketplace pricing:

| Standard price tier | Cards | Share of standard-priced cards |
|---|---:|---:|
| Below €1 | 10,082 | 56.99% |
| €1–€4.99 | 3,711 | 20.98% |
| €5–€19.99 | 2,229 | 12.60% |
| €20–€99.99 | 1,225 | 6.92% |
| €100 and above | 444 | 2.51% |
| **Total** | **17,691** | **100.00%** |

Approximately 77.97% of standard-priced cards have benchmarks below €5, while 9.43% have benchmarks of at least €20.

The mean standard price benchmark is approximately 22.75 times the median, demonstrating the influence of high-priced observations on aggregate averages.

**Business implication**

The observed marketplace contains a broad base of relatively low-priced cards alongside a comparatively small high-priced segment.

Portfolio-wide mean prices may therefore provide a misleading representation of typical marketplace pricing.

**Strategic recommendation**

Adopt a tier-based marketplace monitoring framework that distinguishes lower-priced, intermediate, high-value and premium-priced cards.

Use medians, percentile benchmarks and price distributions as primary analytical measures, with arithmetic means retained as supplementary indicators.

Monitor the high-value and premium-priced segments separately to identify unusual pricing observations and potential changes in marketplace positioning.

**Further validation required**

Transaction volumes, listing availability, card condition, language, transaction-level prices and historical marketplace observations would be required to assess liquidity, purchasing behaviour and the commercial significance of individual price tiers.

The price distribution does not establish consumer affordability, sales concentration or company revenue.

### 4.2. Rarity Categories Exhibit Distinct Marketplace Pricing Profiles

**Key findings**

Among the eligible physical expansion rarity categories displayed in the pricing dashboard:

| Rarity | Median standard price benchmark |
|---|---:|
| Special Illustration Rare | €25.97 |
| Secret Rare | €11.46 |
| Illustration Rare | €7.78 |
| Rare Holo | €6.66 |
| Hyper Rare | €6.23 |

Special Illustration Rare cards have a median standard price approximately 2.27 times that of Secret Rare cards and 3.34 times that of Illustration Rare cards.

**Business implication**

Rarity categories exhibit meaningful differences in observed secondary-market pricing.

These differences provide a basis for investigating the relationship between rarity classification, artwork differentiation, character selection and marketplace positioning.

However, rarity alone cannot explain pricing differences. Release age, character identity, supply availability, gameplay relevance and collector preferences may also contribute.

**Strategic recommendation**

Develop rarity-specific marketplace pricing benchmarks incorporating median prices, upper percentiles, sample sizes and pricing coverage.

Use these benchmarks to identify unusually high-priced or low-priced cards relative to comparable rarity categories.

Investigate the contribution of character representation, expansion characteristics and documented variants before attributing marketplace pricing differences to rarity or artwork alone.

**Further validation required**

A multivariate analysis incorporating character attributes, release age, printing quantities, artwork characteristics, transaction volumes and card condition would be required to isolate individual pricing drivers.

Observed rarity premiums do not establish the optimal retail price, production allocation or pack distribution strategy.

### 4.3. Product Series Pricing Comparisons Must Account for Data Coverage

**Key findings**

Selected physical product series demonstrate substantially different marketplace pricing profiles:

| Product series | Median standard price benchmark | Validated pricing coverage |
|---|---:|---:|
| POP | €6.27 | 70.47% |
| E-Card | €6.04 | 72.51% |
| Sword & Shield | €0.18 | 86.26% |

The POP and E-Card series exhibit considerably higher median standard price benchmarks than Sword & Shield, but both also have lower validated pricing coverage.

**Business implication**

Historical series can exhibit different marketplace pricing profiles, but incomplete pricing coverage introduces potential selection bias.

Higher observed prices may reflect differences in release age, availability, rarity composition and the subset of cards successfully matched to marketplace products.

**Strategic recommendation**

Evaluate product series using a multidimensional benchmarking framework incorporating:

- Median standard price.
- Upper-percentile pricing benchmarks.
- Number of priced cards.
- Validated pricing coverage.
- Share of high-value cards.

Apply minimum sample-size requirements and coverage-based interpretation guidelines before comparing product series.

Investigate high-priced series with incomplete coverage separately rather than treating their observed median prices as definitive portfolio valuations.

**Further validation required**

More complete marketplace matching, historical transaction data, release-age adjustments and comparable rarity distributions would be required to evaluate the drivers of series-level pricing differences.

Coverage thresholds are analytical screening guidelines rather than statistical confidence measures.

### 4.4. Paired Standard and Holo Pricing Reveals Marketplace Differentiation

**Key findings**

The validated marketplace dataset contains:

| Pricing metric | Count |
|---|---:|
| Validated marketplace products | 18,398 |
| Cards with standard pricing | 17,691 |
| Cards with holo pricing | 11,091 |
| Marketplace products with paired standard and holo pricing | 11,088 |

Across marketplace products with both positive standard and holo average prices, the median paired holo-to-standard price ratio is approximately 3.83.

**Business implication**

The paired pricing analysis indicates substantial observed price differentiation between the marketplace's standard and holo pricing fields.

Using paired observations at the marketplace product level provides a more meaningful comparison than dividing independently calculated portfolio-wide standard and holo median prices.

However, the source pricing fields do not necessarily represent perfectly controlled comparisons between otherwise identical printing variants.

**Strategic recommendation**

Maintain a paired marketplace pricing benchmark segmented by rarity, expansion and documented variant characteristics.

Use median paired ratios, absolute price differences and sample sizes to identify categories where finish-related pricing differentiation warrants further investigation.

Prioritize additional metadata validation before using these observations to inform variant development or manufacturing decisions.

**Further validation required**

Printing-specific identifiers, finish definitions, card condition, language, transaction volumes, manufacturing costs and supply availability would be necessary to estimate the incremental commercial value of specific finishes.

The observed ratio is not a causal estimate of the value created by holo treatment.

### 4.5. Marketplace Pricing Exceptions Can Be Identified Through Rule-Based Monitoring

**Analytical framework**

A marketplace pricing surveillance framework was developed using the relative difference between 7-day and 30-day standard average prices.

Eligibility criteria:

- Positive 7-day standard average price.
- 30-day standard average price of at least €5.

Pricing signal classification:

| Signal | Classification rule |
|---|---|
| Positive | Relative difference of +20% or greater |
| Negative | Relative difference of −20% or lower |
| Neutral | Relative difference between −20% and +20%, excluding the boundaries |

Relative difference = (7-day average − 30-day average) / 30-day average.

**Key findings**

| Pricing signal | Marketplace products | Share of eligible products |
|---|---:|---:|
| Positive | 758 | 18.08% |
| Negative | 881 | 21.02% |
| Neutral | 2,553 | 60.90% |
| **Total** | **4,192** | **100.00%** |

Approximately 39.10% of eligible marketplace products exhibit a material difference between their 7-day and 30-day standard average prices.

Selected marketplace pricing exceptions include:

| Card | Expansion | 7-day average | 30-day average | Relative difference |
|---|---|---:|---:|---:|
| Gengar | Skyridge | €1,129.17 | €3,779.18 | −70.12% |
| Charizard | Skyridge | €5,269.77 | €4,052.03 | +30.05% |
| Latias & Latios GX | Team Up | €1,475.71 | €2,432.87 | −39.34% |
| M Rayquaza EX | Ancient Origins | €365.29 | €1,047.23 | −65.12% |
| Rayquaza | Call of Legends | €504.86 | €1,160.05 | −56.48% |
| Rocket's Mewtwo ex | Team Rocket Returns | €624.06 | €1,268.76 | −50.81% |

The interactive Power BI watchlist prioritizes eligible marketplace products by the absolute EUR difference between their 7-day and 30-day average prices.

**Business implication**

Relative price differences provide a normalized screening mechanism, while absolute monetary differences help prioritize potentially material marketplace exceptions.

Combining both measures reduces the influence of large percentage differences associated with very low-priced products.

The resulting watchlist supports exception-based monitoring rather than requiring individual review of every marketplace product.

**Strategic recommendation**

Establish a recurring marketplace surveillance process that:

1. Refreshes validated marketplace pricing snapshots.
2. Applies consistent eligibility and materiality thresholds.
3. Identifies positive and negative pricing exceptions.
4. Prioritizes exceptions by absolute monetary difference.
5. Investigates flagged products using transaction volumes, availability and product-specific context.
6. Retains historical snapshots to support longitudinal analysis.

Use rarity-specific filtering to investigate marketplace pricing exceptions within comparable product categories.

**Further validation required**

The €5 eligibility threshold and ±20% materiality thresholds are analyst-defined screening parameters and have not been optimized against historical commercial outcomes.

The 7-day and 30-day pricing windows overlap. Their differences do not represent independent period-over-period returns, confirmed price movements or forecasts.

Historical snapshots and transaction-level evidence would be required to evaluate price volatility, persistence and the effectiveness of the screening thresholds.

### Analytical Techniques Demonstrated

- Multi-source marketplace data integration.
- Identifier, name and expansion-level matching.
- Data quality validation and coverage reconciliation.
- Conditional aggregation and pricing segmentation.
- Median and percentile-based benchmarking.
- Distribution and outlier analysis.
- Paired pricing comparisons.
- Rule-based exception classification.
- Relative and absolute price difference calculations.
- Marketplace product ranking.
- Materialized analytical views.
- Interactive rarity-based marketplace surveillance.

### Supporting Analytical Assets

- `sql/analysis/08_commercial_pricing_intelligence.sql`
- `docs/PRICING_DATA_CONTRACT.md`
- `docs/DATA_QUALITY_AND_METHODOLOGY.md`
- Power BI Page 05 — The Price of Power

### Interpretation Boundary

All pricing observations originate from a single Cardmarket marketplace snapshot and represent secondary-market pricing information rather than primary-market retail prices.

Card-level pricing benchmarks are calculated using the median of eligible marketplace product average prices associated with each validated card.

Marketplace product-level pricing and card-level pricing benchmarks represent different analytical grains and must not be treated interchangeably.

Missing or excluded marketplace matches do not establish that a card has no commercial value or marketplace presence.

The analysis does not estimate sales volumes, revenue, profitability, market capitalization, inventory value or investment returns. Pricing signals are intended exclusively for analytical screening and further investigation.


---

## 5. Consolidated Strategic Recommendations

### 5.1. Strategic Opportunity Matrix

The analytical findings identify six potential strategic initiatives across product planning, character assortment, creative management and commercial intelligence.

| Strategic initiative | Supporting evidence | Proposed priority |
|---|---|---|
| Marketplace pricing surveillance | 39.10% of eligible marketplace products exhibit material pricing signals | High |
| Digital character assortment screening | 169 species absent from the observed digital catalogue | High |
| Release planning and portfolio benchmarking | 14.80% physical catalogue growth in 2025 | High |
| Rarity and variant benchmarking | Significant differences in observed pricing and documented variant depth | Medium |
| Creative contributor portfolio monitoring | 97.61% of digitally credited illustrator names also appear physically | Medium |
| Promotional assortment optimization | Pokémon cards account for over 90% of both promotional formats | Medium |

Priorities reflect analytical readiness, potential decision-support value and the availability of supporting evidence. They do not represent validated financial returns or organizational priorities.

### 5.2. Proposed Strategic Action Plan

#### Initiative 1 — Establish Marketplace Pricing Surveillance

**Proposed stakeholders:** Commercial Analytics, Market Intelligence and Product Strategy.

**Recommended actions:**

- Refresh marketplace pricing snapshots at a consistent cadence.
- Monitor pricing coverage and marketplace matching quality.
- Apply standardized price segmentation and exception thresholds.
- Investigate material pricing exceptions using product-specific context.

**Proposed success measures:**

- Validated marketplace pricing coverage.
- Percentage of eligible products monitored.
- Percentage of flagged exceptions investigated.
- Time required to identify and review marketplace exceptions.

**Additional requirements:** Historical snapshots, transaction volumes, product availability and printing-specific metadata.

#### Initiative 2 — Develop a Digital Character Assortment Opportunity Pipeline

**Proposed stakeholders:** Digital Product Management, Franchise Strategy and Game Development.

**Recommended actions:**

- Maintain an updated cross-format character coverage matrix.
- Refresh the weighted character opportunity scoring model.
- Evaluate shortlisted candidates through gameplay and consumer research.
- Assess the sensitivity of candidate rankings to alternative scoring assumptions.

**Proposed success measures:**

- Character assortment coverage.
- Generation-level representation indices.
- Number of shortlisted candidates evaluated.
- Player engagement and satisfaction following validated character introductions.

**Additional requirements:** Player behaviour, character preference research, gameplay requirements and product development roadmaps.

#### Initiative 3 — Strengthen Product Release Planning

**Proposed stakeholders:** Product Management, Supply Chain Planning and Operations.

**Recommended actions:**

- Establish historical benchmarks for release frequency and expansion size.
- Develop format-specific and segment-specific planning metrics.
- Monitor deviations from historical release patterns.
- Evaluate alternative release scenarios against operational constraints.

**Proposed success measures:**

- Release schedule adherence.
- Expansion size variance against plan.
- Production lead-time adherence.
- Inventory availability and sell-through.

**Additional requirements:** Production capacity, demand forecasts, manufacturing lead times, inventory and distribution data.

#### Initiative 4 — Integrate Rarity and Variant Intelligence

**Proposed stakeholders:** Product Development, Commercial Analytics and Manufacturing.

**Recommended actions:**

- Maintain separate benchmarks for rarity, variant depth and marketplace pricing.
- Investigate pricing differences across comparable rarity and variant categories.
- Improve printing-level metadata completeness.
- Evaluate assortment complexity alongside manufacturing requirements.

**Proposed success measures:**

- Variant documentation coverage.
- Printing-level marketplace matching coverage.
- Product assortment complexity.
- Manufacturing cost and inventory performance by variant category.

**Additional requirements:** Complete printing records, production quantities, manufacturing costs and finish-specific demand data.

#### Initiative 5 — Monitor Creative Contributor Portfolio Structure

**Proposed stakeholders:** Creative Operations, Product Development and Franchise Management.

**Recommended actions:**

- Monitor contributor representation across formats and product series.
- Assess concentration and diversification of creative contributions.
- Distinguish reused artwork from newly commissioned artwork.
- Evaluate creative resource requirements against upcoming release plans.

**Proposed success measures:**

- Creative contributor concentration.
- Artwork delivery schedule adherence.
- Contributor diversification.
- Creative production costs and capacity utilization.

**Additional requirements:** Contributor identity reconciliation, commissioning records, contractual arrangements and creative production schedules.

#### Initiative 6 — Evaluate Promotional Assortment Opportunities

**Proposed stakeholders:** Marketing, Partnerships and Category Management.

**Recommended actions:**

- Benchmark promotional character representation against main expansions.
- Identify potential character and generation-based promotional themes.
- Evaluate proposed campaigns using audience and channel-specific evidence.
- Incorporate campaign performance data into future promotional planning.

**Proposed success measures:**

- Promotional campaign engagement.
- Customer acquisition and retention.
- Redemption or participation rates.
- Incremental sales and campaign return on investment.

**Additional requirements:** Campaign expenditure, distribution records, audience segmentation and attributable commercial outcomes.

### 5.3. Illustrative Implementation Roadmap

| Phase | Proposed timeframe | Focus | Expected deliverable |
|---|---|---|---|
| Phase 1 | Days 1–30 | Establish analytical monitoring and validate data quality | Baseline portfolio scorecards and pricing exception framework |
| Phase 2 | Days 31–60 | Investigate prioritized assortment and product opportunities | Validated candidate shortlists and product benchmarking assessments |
| Phase 3 | Days 61–90 | Evaluate commercial feasibility and integrate operational evidence | Evidence-supported business cases and proposed pilot initiatives |
| Ongoing | Recurring | Refresh data, monitor performance and refine assumptions | Continuous portfolio intelligence and decision-support reporting |

This roadmap is illustrative and assumes access to relevant stakeholders, internal business data and implementation resources. It does not represent an executed implementation plan.

### 5.4. Decision-Support Framework

The Pokéfolio analytical framework separates strategic decision-making into four stages:

1. **Observe:** Identify measurable patterns within catalogue and marketplace data.
2. **Prioritize:** Apply segmentation, normalized benchmarks and transparent scoring criteria.
3. **Validate:** Incorporate commercial, operational and consumer evidence.
4. **Act and measure:** Evaluate feasible interventions and monitor measurable business outcomes.

The current project primarily addresses the observation and prioritization stages. Validation and implementation would require additional organizational data and stakeholder involvement.

### 5.5. Overall Strategic Conclusion

The Pokémon TCG ecosystem provides a compelling example of a complex product portfolio in which release cadence, character selection, creative differentiation, promotional assortment and secondary-market pricing can be examined through an integrated analytical framework.

Pokéfolio demonstrates how fragmented public datasets can be transformed into structured business intelligence through relational data modelling, rigorous validation, advanced SQL analysis and interactive reporting.

Its primary contribution is not a prediction of commercial performance, but a repeatable framework for identifying opportunities, prioritizing further investigation and supporting more informed strategic discussions.

By maintaining a clear distinction between observed evidence, analytical inference and proposed business action, the project demonstrates a disciplined approach to commercial intelligence that can be applied across consumer products, retail, entertainment and other portfolio-driven industries.