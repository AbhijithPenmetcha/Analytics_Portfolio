# Pokéfolio: Pokémon TCG Product Strategy & Pricing Analytics

## Business Insights & Strategic Implications

**Analysis date:** December 5, 2026  
**Analytical scope:** Physical and digital Pokémon TCG product portfolios and physical secondary-market pricing  
**Pricing source:** Cardmarket  
**Pricing currency:** EUR

## 1. Executive Summary

Pokéfolio analyzes the English-language Pokémon Trading Card Game catalogue to investigate product portfolio evolution, assortment architecture, character representation, rarity differentiation, creative contributor participation, promotional positioning and secondary-market valuation.

The project combines relational data engineering, advanced SQL analytics, statistical benchmarking and business decision-support methodologies.

### Project Scale

| Metric | Result |
|---|---:|
| Unique trading cards | 23,919 |
| Physical cards | 21,439 |
| Digital cards | 2,480 |
| Expansion sets | 221 |
| Product series | 21 |
| Pokémon species | 1,025 |
| Distinct illustrator credit labels | 415 |
| Documented card variants | 30,957 |
| Validated marketplace products | 18,398 |
| Physical cards with validated pricing | 17,696 |
| Positive pricing observations | 190,716 |
| Total relational database records | 325,982 |
| Business-focused SQL queries | 40 |
| Analytical SQL modules | 8 |
| Data acquisition expenditure | $0.00 |

### Key Business Findings

- Physical catalogue expansion has been driven by both increased release frequency and larger assortments.
- Physical-versus-digital expansion size comparisons are sensitive to product mix and historical observation periods.
- Character representation is uneven across generations and product formats.
- The extracted digital catalogue contains 169 species without mapped representation, providing a population for further assortment research.
- Rarity classifications and documented variant multiplicity represent distinct dimensions of product differentiation.
- The digital catalogue exhibits lower illustrator credit concentration despite having fewer distinct contributors.
- Secondary-market valuation varies substantially across rarity classifications and historical product series.
- Conservative marketplace validation provides pricing coverage for 82.54% of the physical catalogue.

The findings support exploratory product strategy and commercial research rather than definitive sales forecasts, retail pricing recommendations or operational decisions.

## 2. Business Objectives

- Evaluate historical product portfolio evolution.
- Benchmark assortment size and variability across product segments.
- Measure character representation, concentration and diversification.
- Identify character assortment research candidates.
- Evaluate rarity and variant differentiation.
- Investigate creative contributor specialization and cross-format participation.
- Assess relative promotional character positioning.
- Evaluate secondary-market price distributions and collectible valuation.
- Benchmark pricing differences across rarity classifications and product series.
- Identify marketplace products exhibiting substantial differences between available pricing-window metrics.

## 3. Product Portfolio and Release Strategy

### 3.1 Portfolio Composition

| Product Format | Cards | Share of Catalogue |
|---|---:|---:|
| Physical | 21,439 | 89.63% |
| Digital | 2,480 | 10.37% |
| Total | 23,919 | 100.00% |

The physical and digital catalogues exhibit different assortment architectures, card category compositions and product segment characteristics.

| Card Category | Physical Share | Digital Share |
|---|---:|---:|
| Pokémon | 83.82% | 92.06% |
| Trainer | 13.48% | 7.94% |
| Energy | 2.70% | 0.00% |

The extracted digital catalogue is more heavily concentrated in Pokémon-category cards.

**Strategic implication:** Physical and digital product formats should be evaluated as distinct assortment architectures rather than directly interchangeable portfolios.

### 3.2 Historical Portfolio Expansion

Historical physical catalogue growth reflects changes in both release frequency and assortment depth.

| Historical Period | Average Annual Releases | Average Annual Listed Cards | Mean Expansion Size |
|---|---:|---:|---:|
| 1999–2002 | 4.00 | 356.25 | 89.06 |
| 2003–2010 | 7.00 | 535.88 | 76.55 |
| 2011–2019 | 7.78 | 793.78 | 102.06 |
| 2020–2025 | 8.67 | 1,264.83 | 145.94 |

Between the earliest and latest completed historical periods:

- Average annual catalogue additions increased approximately 255%.
- Average annual release frequency increased approximately 117%.
- Mean expansion size increased approximately 64%.

Catalogue expansion has therefore involved both more frequent releases and larger individual assortments.

Release frequency and expansion size do not necessarily move together in every historical period.

**Strategic implication:** Product portfolio growth should be decomposed into release frequency and assortment depth when evaluating release calendar architecture.

These figures measure documented catalogue additions rather than production quantities or sales growth.

### 3.3 Comparable Expansion Benchmarking

Unadjusted physical-versus-digital assortment comparisons can be influenced by product segment composition and historical exposure.

Restricting the analysis to qualifying expansion segments during 2024–2025 produces the following comparison:

| Metric | Physical | Digital |
|---|---:|---:|
| Expansions | 14 | 12 |
| Listed cards | 2,508 | 2,015 |
| Mean expansion size | 179.14 | 167.92 |
| Median expansion size | 184.00 | 109.00 |
| Expansion size standard deviation | 64.04 | 87.22 |

Within this comparison population, physical expansions have approximately 6.68% higher mean assortment size and 68.81% higher median assortment size.

Digital expansions exhibit greater observed size variability.

The direction of the mean comparison differs from the unadjusted portfolio comparison.

**Strategic implication:** Product assortment benchmarking should control for product segments and observation periods before interpreting aggregate differences.

The digital catalogue begins in late 2024, so the common-period comparison does not provide identical historical exposure across formats.

### 3.4 Release Cadence

Release cadence analysis identifies changes in the intervals between documented expansion releases across historical product series.

The analysis incorporates chronological ordering, average release intervals, rolling annual catalogue additions and quarterly release distributions.

**Strategic implication:** Release frequency, seasonal distribution and assortment size provide complementary perspectives for product calendar research.

Observed release timing does not independently establish optimal release schedules or seasonal consumer demand.

## 4. Character Representation and Concentration

### 4.1 Fractional Character Attribution

Character representation is evaluated using fractional attribution to prevent multi-species cards from inflating additive portfolio totals.

Each mapped Pokémon-category card contributes a total fractional weight of one across its associated species.

| Format | Mapped Pokémon Cards |
|---|---:|
| Physical | 17,857 |
| Digital | 2,283 |

The analysis incorporates character rankings, cumulative portfolio shares, Herfindahl-Hirschman Index, effective species counts, Gini coefficients and generation-level representation indices.

### 4.2 Character Portfolio Concentration

| Concentration Metric | Physical | Digital |
|---|---:|---:|
| Represented species | 1,025 | 856 |
| Top 10 species share | 5.26% | 5.08% |
| Top 100 species share | 25.38% | 29.39% |
| Character HHI | 15.5159 | 17.9218 |
| Effective species count | 644.50 | 557.98 |
| Gini coefficient | 0.3451 | 0.4662 |

The digital catalogue exhibits greater overall character representation inequality, although its top 10 character share is slightly lower.

This demonstrates that concentration cannot be adequately characterized using only the most represented characters.

The Gini comparison includes the complete species catalogue, including species without mapped representation.

**Strategic implication:** Character portfolio diversification should be evaluated using multiple concentration and coverage measures rather than relying exclusively on top-character rankings.

### 4.3 Generation Representation

Generation representation indices compare each generation's fractional catalogue share against its share of the complete Pokémon species population.

An index above 1 indicates relative overrepresentation.

An index below 1 indicates relative underrepresentation.

Generation I represents approximately 14.73% of the species catalogue but accounts for approximately 26.96% of physical and 29.35% of digital fractional character representation.

Historical representation differs from recent character allocation.

Common-period comparisons provide additional context for evaluating newer Pokémon generations with shorter historical exposure.

**Strategic implication:** Generation-level representation indices can support assortment diversification research, provided historical exposure and product format differences are considered.

Relative overrepresentation does not independently establish consumer preference.

## 5. Character Assortment Research Prioritization

### 5.1 Digital Representation Gaps

| Metric | Result |
|---|---:|
| Complete species catalogue | 1,025 |
| Species represented physically | 1,025 |
| Species represented digitally | 856 |
| Digital species coverage | 83.51% |
| Species without mapped digital representation | 169 |

The 169 species without mapped digital representation constitute an observed catalogue research population.

Their absence from the extracted digital catalogue does not independently establish their absence from all current or future digital products.

### 5.2 Opportunity Segmentation

The research model separates species without mapped digital representation according to recent physical expansion participation.

| Opportunity Segment | Species |
|---|---:|
| Recent recurring physical representation; digital gap | 73 |
| Recent single-expansion representation; digital gap | 60 |
| Historical physical representation only; digital gap | 36 |
| Already digitally represented | 856 |
| Total | 1,025 |

Recent physical representation is evaluated using qualifying physical expansions during 2024–2025.

The first two segments provide 133 eligible research candidates for weighted prioritization.

### 5.3 Weighted Research Prioritization

Eligible candidates are ranked using three normalized criteria.

| Scoring Component | Base Weight |
|---|---:|
| Recent fractional physical representation | 50% |
| Recent physical expansion breadth | 30% |
| Historical fractional physical representation | 20% |

Percentile-based component scores are combined into a weighted research priority score.

Kyurem and Victini emerge as the two highest-ranked candidates under the base weighting scenario.

| Candidate | Base Priority Score |
|---|---:|
| Kyurem | 97.97 |
| Victini | 94.59 |

These scores represent relative catalogue-based research priority, not probabilities of commercial success.

### 5.4 Scenario and Sensitivity Analysis

| Scenario | Recent Representation | Expansion Breadth | Historical Representation |
|---|---:|---:|---:|
| Base | 50% | 30% | 20% |
| Recency-focused | 70% | 20% | 10% |
| Breadth-focused | 30% | 60% | 10% |
| Legacy-focused | 30% | 20% | 50% |

The four strategic weighting scenarios evaluate ranking sensitivity and identify candidates whose research priority remains relatively stable under alternative assumptions.

**Strategic implication:** The model provides a transparent shortlist for further digital assortment research, consumer testing and product feasibility evaluation.

It does not establish unmet consumer demand, forecast revenue or recommend immediate product launches.

The weighting assumptions are analyst-defined, and recent representation and expansion breadth may be correlated.

## 6. Rarity and Variant Differentiation

### 6.1 Rarity Portfolio Architecture

Rarity classifications are retained as documented rather than forced into a universal hierarchy across physical and digital formats.

Shannon entropy, effective rarity counts and normalized evenness measure different dimensions of rarity diversity.

The analysis distinguishes the number of rarity classifications from the distribution of cards across those classifications.

**Strategic implication:** Rarity architecture can be evaluated as a product differentiation mechanism using both classification breadth and assortment balance.

Catalogue rarity composition does not establish manufacturing quantities or card pull probabilities.

### 6.2 Official Numbering and Additional Catalogue Entries

Cards with numeric identifiers beyond official set counts are analyzed separately from aggregate differences between official and listed card counts.

These metrics describe different aspects of expansion architecture and must not be treated as interchangeable.

**Strategic implication:** Official numbering and additional catalogue entries provide complementary perspectives for researching collectible assortment design.

### 6.3 Variant Differentiation

The catalogue contains 30,957 documented variant records.

Variant information is available for 16,669 physical cards, representing 77.75% of the physical catalogue.

Primary SQL variant comparisons are restricted to qualifying physical expansion sets with reconciled catalogue counts. Variant documentation coverage is measured separately and does not establish complete enumeration of available variants. Dashboard comparisons use their own documented physical expansion and rarity eligibility filters.

Rarity classification and documented variant multiplicity represent distinct dimensions of product differentiation.

**Strategic implication:** Product differentiation analysis should consider rarity, printing treatments and documented variants independently.

Missing variant documentation does not establish the absence of variants, and documented variant counts do not represent production quantities.

## 7. Creative Contributor Strategy

### 7.1 Illustrator Participation

The catalogue contains 415 distinct illustrator credit labels across 23,207 credited cards.

| Metric | Physical | Digital |
|---|---:|---:|
| Distinct illustrator credit labels | 410 | 209 |
| Credited cards | 20,727 | 2,480 |

A total of 204 illustrator credit labels appear in both formats.

Approximately 97.61% of digital illustrator credit labels also appear in the physical catalogue.

This indicates substantial observed cross-format continuity in creative contributor credits.

### 7.2 Creative Contributor Concentration

Despite having fewer distinct contributors, the digital catalogue exhibits lower creative contributor concentration.

| Metric | Physical | Digital |
|---|---:|---:|
| Top 10 contributor share | 33.82% | 23.95% |
| Contributor HHI | 192.7722 | 141.5778 |
| Effective contributor count | 51.87 | 70.63 |

The digital catalogue distributes documented card credits more evenly across its contributor population according to these concentration measures.

### 7.3 Category Specialization

Category-level location quotients compare an illustrator's card category distribution against the corresponding portfolio category distribution.

These indices identify observed category specialization patterns.

Toyste Beach, for example, exhibits strong Trainer card specialization in both physical and digital formats.

**Strategic implication:** Cross-format participation, concentration and category specialization can support research into creative portfolio composition and contributor diversification.

These metrics describe documented creative credits rather than employment, productivity, contractual responsibilities, compensation or workload.

## 8. Promotional Character Positioning

Promotional character allocation is evaluated relative to expansion character allocation using fractional representation shares.

The exploratory 2020–2025 comparison covers:

| Population | Fractional Character Cards |
|---|---:|
| Physical promotional collections | 332 |
| Other physical expansions | 5,930 |

The promotional representation index compares a species' share of promotional representation against its share of expansion representation.

An index above 1 indicates higher relative representation within promotional collections.

Pikachu leads observed promotional representation, while selected characters including Feraligatr and Generation IX starter Pokémon exhibit elevated relative promotional representation.

**Strategic implication:** Relative promotional representation can support research into character positioning and differences between promotional and expansion assortment architecture.

Small promotional samples and set-level release-date attribution limit interpretation.

These findings do not establish marketing effectiveness, campaign performance or consumer response.

## 9. Commercial Pricing Analytics

### 9.1 Marketplace Coverage

The commercial pricing module integrates Cardmarket's official downloadable product catalogue and price guide.

The pricing population is restricted to validated physical Pokémon Single products.

| Pricing Metric | Result |
|---|---:|
| Complete physical catalogue | 21,439 |
| Validated priced cards | 17,696 |
| Validated pricing coverage | 82.54% |
| Cards with standard pricing benchmark | 17,691 |
| Standard benchmark coverage | 82.52% |
| Cards with holo pricing benchmark | 11,091 |
| Validated marketplace products | 18,398 |
| Positive pricing observations | 190,716 |

The conservative marketplace matching methodology prioritizes association reliability over maximum coverage.

Unpriced physical cards remain in the analytical dataset to preserve accurate coverage denominators.

### 9.2 Portfolio Price Segmentation

The primary card-level pricing benchmark is the median of available positive standard average pricing observations across validated marketplace products associated with each card.

The physical portfolio is segmented into mutually exclusive price tiers.

| Pricing Tier | Physical Cards |
|---|---:|
| Unavailable standard benchmark | 3,748 |
| Under €1 | 10,082 |
| €1 to below €5 | 3,711 |
| €5 to below €20 | 2,229 |
| €20 to below €100 | 1,225 |
| €100 and above | 444 |
| Total | 21,439 |

Among the 17,691 cards with available standard pricing benchmarks:

- Approximately 56.99% have benchmarks below €1.
- Approximately 77.97% have benchmarks below €5.
- Approximately 9.43% have benchmarks of €20 or more.
- Approximately 2.51% have benchmarks of €100 or more.

The observed portfolio contains a large population of relatively low-priced catalogue cards alongside a smaller high-value collectible segment.

**Strategic implication:** Price-tier segmentation provides a framework for researching secondary-market collectible positioning and identifying differences in valuation distributions across product groups.

These tiers do not represent official retail price points or consumer affordability.

### 9.3 Rarity Valuation Benchmarking

Rarity valuation analysis is restricted to eligible physical expansion cards with classified rarities and available positive standard pricing benchmarks.

Minimum group-size requirements reduce the influence of extremely small rarity populations.

Selected rarity benchmarks include:

| Rarity | Median Standard Benchmark |
|---|---:|
| Special Illustration Rare | €25.97 |
| Secret Rare | €11.46 |
| Illustration Rare | €7.78 |
| Rare Holo | €6.66 |
| Hyper Rare | €6.23 |
| Ultra Rare | €5.22 |

Special Illustration Rare exhibits the highest median benchmark among the qualifying rarity groups.

| Special Illustration Rare Metric | Result |
|---|---:|
| Catalogue cards | 238 |
| Cards with standard pricing | 226 |
| Pricing coverage | 94.96% |
| 25th percentile | €17.00 |
| Median | €25.97 |
| 75th percentile | €55.58 |
| 90th percentile | €149.20 |
| Portfolio valuation index | 55.26 |

The median Special Illustration Rare benchmark is approximately 55 times the median benchmark of the applicable reference portfolio.

The wide distribution also demonstrates substantial valuation variation within a single rarity classification.

**Strategic implication:** Rarity-level valuation distributions can support research into collectible differentiation and relative secondary-market positioning.

The analysis does not isolate the causal effect of rarity, artwork, character popularity, card age or scarcity on price.

### 9.4 Product Series Valuation

Product series benchmarking evaluates median standard pricing, upper-percentile valuation, coverage and high-value card representation.

Selected historical product series illustrate the importance of reporting valuation alongside coverage.

| Product Series | Median Standard Benchmark | Pricing Coverage |
|---|---:|---:|
| POP | €6.27 | 70.47% |
| E-Card | €6.04 | 72.51% |

The E-Card series exhibits a 90th-percentile standard benchmark of €147.39.

Historical series may exhibit elevated secondary-market valuation benchmarks while also having incomplete marketplace coverage.

**Strategic implication:** Historical product series can provide useful reference populations for collectible portfolio research, provided coverage limitations and differences in product age are explicitly considered.

Higher secondary-market prices do not establish stronger historical sales performance, greater profitability or superior investment returns.

### 9.5 Paired Marketplace Pricing Differentiation

Paired pricing analysis compares positive standard and holo average fields within the same validated marketplace product.

The group-level benchmark is the median of individual paired pricing ratios.

| Rarity | Paired Products | Median Holo-to-Standard Ratio |
|---|---:|---:|
| Common | 4,215 | 4.67 |
| Uncommon | 3,886 | 4.33 |
| Rare | 2,435 | 2.32 |

For qualifying Common marketplace products, the median paired holo pricing metric is approximately 4.67 times the corresponding standard pricing metric.

Approximately 99.29% of qualifying Common products exhibit a higher holo pricing metric.

Relative pricing ratios should be interpreted alongside absolute euro differences. For Common products, the median absolute difference is €0.26.

A substantial relative ratio can therefore coexist with a relatively small absolute pricing difference.

**Strategic implication:** Collectible differentiation research should examine both relative and absolute valuation differences rather than relying exclusively on percentage premiums.

The standard and holo fields are marketplace pricing classifications. These comparisons do not independently establish verified causal foil premiums.

### 9.6 Relative Pricing Window Signals

The pricing-window analysis compares Cardmarket's standard `avg7` and `avg30` fields from the same pricing snapshot.

Relative difference = (avg7 / avg30 − 1) × 100.

Eligible marketplace products require:

- A positive seven-day average field.
- A thirty-day average field of at least €5.

Products are classified using analyst-defined positive and negative 20% thresholds.

Selected examples demonstrate the magnitude of observed pricing-window differences.

| Card | Expansion | Seven-Day Average Field | Thirty-Day Average Field | Relative Difference |
|---|---|---:|---:|---:|
| Gengar | Skyridge | €1,129.17 | €3,779.18 | −70.12% |
| Charizard | Skyridge | €5,269.77 | €4,052.03 | +30.05% |

These observations illustrate substantial differences between overlapping pricing-window metrics.

**Strategic implication:** Relative pricing-window comparisons can identify marketplace products warranting additional investigation into transaction activity, condition mix, collectible characteristics and subsequent pricing observations.

The analysis does not establish historical price trajectories, realized returns or future price movements.

The integrated dataset contains only one pricing snapshot.

## 10. Strategic Research Opportunities

The analytical findings support five complementary areas of business research.

| Research Area | Analytical Evidence | Potential Next Action |
|---|---|---|
| Product portfolio architecture | Historical release frequency, assortment size and segment composition | Evaluate alternative assortment and release calendar structures |
| Character assortment | Digital representation gaps and weighted candidate prioritization | Develop a shortlist for consumer and product feasibility research |
| Collectible differentiation | Rarity diversity, variant documentation and valuation distributions | Investigate relationships between collectible treatments and perceived value |
| Creative and promotional positioning | Contributor concentration, specialization and relative promotional representation | Evaluate portfolio diversification and character positioning |
| Secondary-market intelligence | Price tiers, rarity benchmarks, paired ratios and pricing-window differences | Prioritize collectible valuation research and future snapshot monitoring |

These opportunities are research hypotheses and decision-support applications.

Operational implementation would require additional evidence, including:

- Consumer research and engagement metrics.
- Official sales and revenue data.
- Manufacturing and distribution costs.
- Inventory and availability information.
- Product development constraints.
- Licensing and creative production considerations.
- Historical marketplace observations.
- Transaction-level condition, language and volume information.

## 11. Analytical Methods

The project demonstrates:

- Relational joins and common table expressions.
- Conditional aggregation and filtered aggregates.
- Window functions and cumulative distributions.
- Dense ranking and percentile ranking.
- Historical release analysis and rolling averages.
- Statistical distribution benchmarking.
- Quartiles, interquartile ranges and percentile comparisons.
- Coefficients of variation and Z-scores.
- Fractional character attribution.
- HHI and Gini concentration metrics.
- Shannon entropy and effective diversity measures.
- Location quotients and representation indices.
- Multicriteria weighted scoring.
- Scenario and sensitivity analysis.
- Marketplace identifier reconciliation.
- Normalized pricing fact architecture.
- Median-based valuation benchmarking.
- Paired pricing ratio analysis.
- Coverage-aware portfolio comparisons.
- Indexed PostgreSQL materialized views.

Historical release analysis and pricing-window comparisons are distinct methodologies. The former uses documented release dates, while the latter compares pricing metrics within a single snapshot.

## 12. SQL Analysis Inventory

| Module | Queries | Primary Business Application |
|---|---:|---|
| Executive portfolio overview | 5 | Portfolio composition and concentration |
| Historical release strategy | 5 | Catalogue evolution and release cadence |
| Expansion size benchmarking | 5 | Assortment architecture and distribution analysis |
| Character representation | 5 | Character and generation portfolio concentration |
| Character assortment opportunities | 5 | Research candidate prioritization |
| Rarity and variant strategy | 5 | Collectible differentiation |
| Illustrator and promotional strategy | 5 | Creative and promotional positioning |
| Commercial pricing intelligence | 5 | Secondary-market valuation analytics |
| Total | 40 | Integrated product and pricing analytics |

All analytical modules are maintained as reproducible SQL scripts.

## 13. Dashboard Translation

The analytical findings have been translated into a completed five-page Power BI report containing 20 analytical visuals, 25 KPI cards and three selective cross-filtering interactions.

### Page 1 — The Big Picture

Executive portfolio overview, physical catalogue growth, physical and digital portfolio composition, leading product series and card category mix.

### Page 2 — The Evolution

Historical release frequency, average release size, product series expansion benchmarking, product segment composition and comparable physical-versus-digital expansion sizes.

### Page 3 — Beyond the Pokédex

Cross-format character representation, generation-level representation indices, digital assortment gaps and weighted character opportunity prioritization.

### Page 4 — The Art of the Game

Leading illustrator contributions, cross-format illustrator participation, promotional catalogue composition and documented variant depth across selected rarity categories.

### Page 5 — The Price of Power

Validated marketplace pricing coverage, standard price distribution, rarity-based price benchmarks, series-level pricing and coverage, paired pricing metrics and marketplace pricing exceptions.

### Selective Report Interactions

- Page 1: Product series selection filters the card category composition visual.
- Page 2: Product series selection filters historical release frequency and average release size.
- Page 5: Rarity selection filters the marketplace pricing exception watchlist.

Portfolio-level KPI cards remain unchanged by these selective visual interactions.

The dashboard preserves the distinction between card-level, character-level, variant-level and marketplace product-level analytical grains.

The report is designed to communicate selected strategic findings rather than reproduce all 40 SQL query outputs individually.

Detailed business recommendations are maintained in `docs/STRATEGIC_RECOMMENDATIONS.md`.

A concise project overview is maintained in `docs/EXECUTIVE_SUMMARY.md`.

## 14. Limitations and Governance

### Catalogue Limitations

- Catalogue card counts do not represent units manufactured, inventory, sales or revenue.
- Character representation is not a direct measure of consumer popularity or demand.
- Physical and digital formats differ in product architecture, gameplay and catalogue history.
- Set release dates do not necessarily represent individual card release dates.
- The 2026 calendar year is incomplete.
- Incomplete metadata coverage can influence observed results.
- The other physical expansions segment includes certain specialized products.
- Rarity classifications do not establish pull probabilities.
- Documented variant coverage does not guarantee exhaustive variant enumeration.
- Illustrator credits may represent individuals, studios or organizations.

### Pricing Limitations

- Secondary-market prices are not official retail prices or company revenue.
- The pricing dataset contains one marketplace, one currency and one source snapshot.
- Marketplace coverage is incomplete and varies across product groups.
- Conservative marketplace matching may introduce selection bias.
- Available pricing metrics do not consistently identify condition, language or grading status.
- Multiple marketplace products may represent different collectible printings.
- Card-level median benchmarks are not transaction-weighted prices.
- Standard and holo source fields do not independently establish verified physical printing treatments.
- Pricing-window comparisons do not establish historical price changes or future returns.
- Detailed marketplace metric calculation conventions require further verification.

### Decision-Support Limitations

- Analytical thresholds, historical periods and model weights are analyst-defined assumptions.
- Opportunity scores are not forecasts of consumer demand or commercial success.
- Observed associations do not establish causal relationships.
- Minimum group-size thresholds do not establish statistical significance.
- Actual product decisions require additional consumer, operational and commercial evidence.

### Publication Governance

Production pricing data is obtained directly from Cardmarket's official downloadable datasets.

Raw marketplace data, copyrighted artwork, database backups and unreviewed embedded third-party datasets are excluded from public distribution by default.

Published analytical assets retain source attribution; the publication scope excludes raw datasets and embedded Power BI data.

Detailed governance decisions are maintained in `DATA_SOURCES.md`.

Pricing definitions are maintained in `docs/PRICING_DATA_CONTRACT.md`.

Data quality procedures and analytical safeguards are maintained in `docs/DATA_QUALITY_AND_METHODOLOGY.md`.

## 15. Analytical Status

| Project Component | Status |
|---|---|
| Metadata extraction and transformation | Completed |
| Relational database development | Completed |
| Metadata validation | Completed |
| Exploratory business SQL analysis | Completed |
| Marketplace pricing source selection | Completed |
| Marketplace matching and validation | Completed |
| Pricing transformation and database integration | Completed |
| Commercial pricing SQL analysis | Completed |
| Analytical views | Completed |
| Materialized dashboard datasets | Completed |
| Power BI KPI implementation | Completed |
| Interactive dashboard development | Completed |
| Executive summary | Completed |
| Business insights documentation | Completed |
| Strategic recommendations | Completed |
| Dashboard metric reconciliation | Completed |
| Dashboard interaction testing | Completed |
| Final source-level numerical review | Selected findings reconciled; exhaustive source-level review not performed |
| Clean-environment reproducibility verification | Deferred; not performed |
| Publication governance review | Conservative publication scope selected; not legal clearance |
| Portfolio deliverables | Complete; code, documentation and static dashboard previews |

The integrated analytical database, SQL analysis modules and Power BI report have been developed.

The final portfolio package includes reconciled documentation, source attribution and organized repository assets. Full clean-environment reconstruction was outside the completed validation scope.

Pokéfolio is an independent educational and professional portfolio project and is not affiliated with or endorsed by The Pokémon Company International or the respective data providers.