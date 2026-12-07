# Data Sources, Licensing and Governance

## Project Overview

**Project:** Pokéfolio: Pokémon TCG Product Strategy & Pricing Analytics

**Purpose:** Independent, non-commercial educational and professional portfolio project demonstrating relational database design, SQL analytics, data engineering, business intelligence and commercial strategy.

**Initial source review:** December 4, 2026  
**Latest governance review:** December 5, 2026  
**Data acquisition expenditure:** $0.00

## 1. Data Source Inventory

| Source | Data Domain | Currency | Final Status |
|---|---|---|---|
| PokéAPI | Pokémon species and attributes | N/A | Integrated |
| TCGdex | Trading cards, expansions, variants and marketplace identifiers | N/A | Integrated |
| Cardmarket direct data exports | Secondary-market pricing and product catalogue | EUR | Integrated |
| TCGplayer via TCGdex | Secondary-market pricing | USD | Evaluated; not integrated |
| Cardmarket via TCGdex API | Secondary-market pricing | EUR | Evaluated; replaced by direct exports |

The final project integrates three primary data sources. Production pricing data is obtained directly from Cardmarket rather than through a third-party pricing API.

## 2. PokéAPI

- Website: https://pokeapi.co/
- API: https://pokeapi.co/api/v2/
- Documentation: https://pokeapi.co/docs/v2
- Repository: https://github.com/PokeAPI/pokeapi
- License: BSD 3-Clause repository license
- License reference: https://github.com/PokeAPI/pokeapi/blob/master/LICENSE.md

### Integrated Data

- National Pokédex identifiers
- Pokémon species names
- Species categories
- Generations
- Pokémon types
- Biological and classification attributes
- Evolution relationships
- Base statistics

### Extraction Results

| Metric | Result |
|---|---:|
| Pokémon species | 1,025 |
| Game type classifications | 18 |
| Pokémon-type relationships | 1,551 |

### Governance

- Cache API responses locally.
- Avoid unnecessary repeated requests.
- Preserve source attribution and applicable license notices.
- Maintain reproducible extraction procedures.
- Do not assume the repository license grants rights to underlying Pokémon intellectual property.

## 3. TCGdex

- Website: https://tcgdex.dev/
- API: https://api.tcgdex.net/v2/en
- Repository: https://github.com/tcgdex/cards-database
- License: MIT repository license
- License reference: https://github.com/tcgdex/cards-database/blob/master/LICENSE
- Source repository commit: `bb47efe9685679c04413fcebd6881056c2982b5f`

### Integrated Data

- Trading card identifiers
- Card names and categories
- Expansion sets and release dates
- Product series
- Rarity classifications
- Illustrators
- National Pokédex mappings
- Documented card variants
- Selected product attributes
- Third-party marketplace product identifiers
- Third-party marketplace expansion identifiers

### Extraction Method

Expansion metadata was obtained through the TCGdex API. Card-level metadata was extracted from a locally cloned version of the TCGdex source database using structured TypeScript parsing.

Cardmarket identifiers were subsequently extracted from card-level, variant-level and expansion-level source definitions to establish relationships between the TCGdex catalogue and Cardmarket's official downloadable datasets.

### Extraction Results

| Metric | Result |
|---|---:|
| Trading cards | 23,919 |
| Physical trading cards | 21,439 |
| Digital trading cards | 2,480 |
| Expansion sets | 221 |
| Product series | 21 |
| Documented card variants | 30,957 |
| Card-Pokémon relationships | 20,286 |
| Card-type relationships | 20,461 |
| Cardmarket mapping records | 31,616 |
| Unique Cardmarket card-product pairs | 22,724 |

### Governance

- Preserve source identifiers and repository version information.
- Maintain source attribution.
- Retain applicable copyright and license notices.
- Use caching, request throttling and retry handling for API requests.
- Prefer local source parsing over unnecessary bulk API requests.
- Treat third-party marketplace pricing separately from repository licensing.
- Exclude copyrighted card artwork from public repository files by default.

## 4. TCGplayer

- Website: https://www.tcgplayer.com/
- Evaluated access method: TCGdex API
- Currency: USD
- Evaluated benchmark: `marketPrice`
- Terms: https://help.tcgplayer.com/hc/en-us/articles/360061115874-TCGplayer-API-Terms-Conditions

### Evaluation Outcome

TCGplayer was evaluated during the preliminary pricing feasibility assessment but was not selected for full-scale pricing integration.

The decision reflects uncertainty regarding downstream usage permissions, bulk collection requirements and public portfolio distribution.

### Governance

- No production TCGplayer pricing dataset is included in the final analytical database.
- Preliminary feasibility results are retained for methodological transparency.
- Raw TCGplayer pricing data will not be redistributed.
- Future integration requires a separate review of applicable usage permissions.
- USD pricing is excluded from the final commercial pricing analyses.

## 5. Cardmarket

- Website: https://www.cardmarket.com/
- Final access method: Official downloadable product catalogue and price guide
- Currency: EUR
- Product catalogue: https://www.cardmarket.com/en/Magic/Data/Product-List
- Price guide: https://www.cardmarket.com/en/Magic/Data/Price-Guide
- General terms: https://www.cardmarket.com/en/Pokemon/Policies/GeneralTermsAndConditions/GB

### 5.1 Data Access and Usage Basis

Cardmarket has publicly announced the availability of downloadable product catalogue and pricing datasets as an alternative to restricted API access.

Relevant official announcements:

- [The State of Cardmarket 2024](https://insight.cardmarket.com/en/Articles/the-state-of-cardmarket-2024), March 25, 2024.
- [What's New on Cardmarket? (7/2025)](https://insight.cardmarket.com/en/Articles/whats-new-on-cardmarket-7-2025), August 11, 2025.

The 2024 announcement describes the intended public availability and reuse of the product catalogue and price guide.

The July 2025 update confirms that the datasets are publicly available, updated daily and may be incorporated into users' own applications without additional API access or permission.

These statements provide the basis for selecting direct Cardmarket exports for this educational analytics project.

The project does not interpret these announcements as an unrestricted license to redistribute all Cardmarket content, copyrighted artwork or other third-party intellectual property.

### 5.2 Source Files

The Pokémon Singles datasets were downloaded directly from Cardmarket on December 5, 2026.

| File | Purpose |
|---|---|
| `products_singles_6.json` | Marketplace product identifiers, names and expansion identifiers |
| `price_guide_6.json` | Marketplace pricing metrics |

Local storage directory:

`data/raw/cardmarket/`

### Source Snapshot Metadata

| Attribute | Value |
|---|---|
| Product catalogue timestamp | 2026-12-05T11:53:05+01:00 |
| Price guide timestamp | 2026-12-05T00:53:12+01:00 |
| Price guide timestamp in UTC | 2026-12-04T23:53:12Z |
| Marketplace | Cardmarket |
| Currency | EUR |
| Product category | Pokémon Single |
| Category identifier | 51 |

The pricing dataset represents a single marketplace snapshot, not a longitudinal transaction history.

### 5.3 Source Data Profiling

| Metric | Observed Result |
|---|---:|
| Pokémon Single product records | 76,067 |
| Total price guide records before category filtering | 81,299 |
| Pokémon Single price guide records | 76,065 |
| Duplicate product identifiers | 0 |
| Duplicate price identifiers | 0 |

Only Pokémon Single records are eligible for the final pricing integration.

### 5.4 Pricing Metrics

The source price guide contains the following pricing fields:

| Metric | Standard Source Field | Holo Source Field |
|---|---|---|
| Average | `avg` | `avg-holo` |
| Low | `low` | `low-holo` |
| Trend | `trend` | `trend-holo` |
| One-day average field | `avg1` | `avg1-holo` |
| Seven-day average field | `avg7` | `avg7-holo` |
| Thirty-day average field | `avg30` | `avg30-holo` |

The project preserves the original marketplace metric identifiers.

The analytical labels `standard` and `holo` distinguish the two groups of source pricing fields. They do not independently establish the physical printing, finish, language or condition of a specific card.

The primary card-level pricing benchmark is the median of available positive `avg` values across validated marketplace products associated with a card.

The precise marketplace calculation methodology, transaction inclusion criteria and weighting conventions require further verification.

### 5.5 Governance

- Obtain pricing directly from official downloadable datasets.
- Preserve marketplace product identifiers and expansion identifiers.
- Preserve source snapshot timestamps.
- Retain the original metric identifiers.
- Store pricing exclusively in EUR.
- Exclude missing and zero-valued observations from positive pricing benchmarks.
- Retain raw source files locally for reproducibility.
- Do not publish raw marketplace pricing files or full database backups.
- Attribute Cardmarket when presenting marketplace pricing insights.
- Review embedded pricing data before distributing Power BI files.
- Avoid unauthorized scraping or unnecessary API requests.

## 6. Preliminary Data Quality and Pricing Feasibility Assessment

**Assessment date:** December 4, 2026

| Metric | Observed Result |
|---|---:|
| Pokémon species catalogue | 1,025 |
| Unique trading card IDs | 23,919 |
| Unique expansion IDs | 221 |
| Duplicate card IDs | 0 |
| Duplicate expansion IDs | 0 |
| Pricing feasibility sample | 100 cards |
| TCGplayer pricing coverage | 90% |
| Cardmarket pricing coverage | 92% |
| Either marketplace coverage | 94% |
| Both marketplaces coverage | 88% |
| Preliminary species mapping coverage | 98.82% |

The pricing assessment used a disproportionate stratified sample with a fixed random seed of 42.

These preliminary results informed source selection and feasibility assessment. They are not final catalogue-wide pricing coverage measurements.

## 7. Final Pricing Integration and Validation

**Assessment date:** December 5, 2026

### 7.1 Marketplace Identifier Validation

The integration process applies conservative validation rules to reduce incorrect card-product associations.

Validation includes:

1. Extraction of explicit marketplace identifiers from TCGdex source definitions.
2. Deduplication of card-product relationships.
3. Identification and exclusion of ambiguous marketplace identifiers shared across multiple cards.
4. Verification against Cardmarket's official product catalogue.
5. Verification of available positive average pricing.
6. Normalized card-name comparison.
7. Validation of marketplace expansion identifiers against TCGdex expansion mappings.

Records failing the applicable validation criteria are excluded from the final pricing population.

### 7.2 Coverage Reconciliation

| Validation Stage | Physical Cards | Coverage |
|---|---:|---:|
| Total physical catalogue | 21,439 | 100.00% |
| Cards with marketplace identifiers | 20,630 | 96.23% |
| Official marketplace product match | 20,629 | 96.22% |
| Positive standard or holo average | 20,603 | 96.10% |
| Unambiguous positive average | 19,107 | 89.12% |
| Unambiguous, name-matched positive average | 18,694 | 87.20% |
| Final expansion-validated pricing | 17,696 | 82.54% |
| Final standard pricing benchmark | 17,691 | 82.52% |
| Final holo pricing benchmark | 11,091 | 51.73% |

Coverage percentages use the complete physical catalogue as the denominator.

Digital cards are excluded from the Cardmarket pricing population.

### 7.3 Final Pricing Dataset

| Metric | Result |
|---|---:|
| Validated marketplace products | 18,398 |
| Validated card-product relationships | 18,398 |
| Distinct validated priced cards | 17,696 |
| Positive pricing observations | 190,716 |
| Standard pricing observations | 110,280 |
| Holo pricing observations | 80,436 |
| Missing source values excluded | 26,052 |
| Zero source values excluded | 4,008 |
| Total pricing integration records | 227,512 |

The final dataset prioritizes validated relationships over maximum pricing coverage.

Excluded relationships may include legitimate alternative printings, promotional variants or naming differences that cannot be reliably reconciled using the available metadata.

Exclusion does not necessarily indicate an error in the original source.

## 8. Data Management Policy

- Preserve original source identifiers.
- Retain source-provided timestamps and record extraction timestamps in UTC.
- Retain source provenance and repository version information.
- Preserve missing values rather than imputing zero.
- Validate primary keys, foreign keys and analytical data grain.
- Maintain reproducible extraction, transformation and loading procedures.
- Store credentials outside source code.
- Maintain environment configuration templates without credentials.
- Exclude raw datasets, processed datasets and database backups from version control.
- Maintain separate relational, analytical and dashboard-ready database layers.
- Refresh materialized views in dependency order when underlying data changes.
- Review Power BI files for embedded third-party data before distribution.

### Local Data Storage

The following directories are reserved for local data management and are excluded from public version control:

- `data/raw/`
- `data/processed/`
- `data/cache/`
- `data/private/`

Database credentials, environment files containing secrets and database backups must not be committed to the public repository.

## 9. Analytical Limitations

### 9.1 Secondary-Market Pricing

Secondary-market pricing is not equivalent to:

- Official Pokémon retail pricing
- Company revenue
- Profit margins
- Sales volume
- Inventory availability
- Market share
- Direct measures of consumer demand
- Realized investment returns

Pricing comparisons should account for relevant differences in rarity, card age, variants, condition, language, marketplace methodology and currency wherever available.

### 9.2 Pricing Coverage and Selection Bias

Pricing coverage varies across product series, rarity classifications and product segments.

The conservative matching methodology may disproportionately exclude older cards, promotional printings, trainer kits and products with incomplete source metadata.

Consequently, pricing findings describe the validated analytical population and should not automatically be generalized to the entire Pokémon TCG catalogue.

### 9.3 Pricing Snapshot Limitations

The project uses a single Cardmarket pricing snapshot.

Comparisons between `avg7` and `avg30` represent differences between source pricing-window metrics available at the snapshot date.

They do not establish:

- Historical price trajectories
- Realized price appreciation
- Transaction-level price changes
- Future price movements
- Sales velocity

### 9.4 Variant Pricing Limitations

Paired standard and holo pricing metrics are compared within validated marketplace products.

These comparisons represent marketplace pricing differentiation and should not be interpreted as verified causal foil premiums.

The source data does not provide sufficient detail to isolate printing treatment, condition, language, scarcity or other potential valuation drivers.

### 9.5 Catalogue Representation

Card counts represent documented catalogue entries rather than production quantities, sales quantities or inventory units.

Character representation, illustrator participation and promotional representation are catalogue-based analytical measures.

They do not directly establish character popularity, marketing effectiveness or consumer demand.

## 10. Publication Policy

The public repository is intended to contain:

- Original Python extraction and transformation code
- SQL schema definitions
- Data validation scripts
- Analytical SQL queries
- Materialized view definitions
- Database architecture
- Analytical methodology
- Source attribution and governance documentation
- Permitted aggregate findings and visualizations

The following are excluded from public distribution by default:

- Raw marketplace pricing datasets
- Full third-party source database copies
- Copyrighted card artwork
- Database backups
- Credentials and private configuration files
- Unreviewed Power BI files containing embedded third-party datasets

Derived findings and dashboard visualizations must retain appropriate source attribution and be reviewed for applicable publication restrictions.

The project adopts a conservative publication policy even where source providers permit broader application-level data reuse.

## 11. Intellectual Property Disclaimer

This is an independent educational and professional portfolio project. It is not affiliated with, sponsored by or endorsed by The Pokémon Company International, Nintendo, Game Freak, Creatures, PokéAPI, TCGdex, TCGplayer or Cardmarket.

Pokémon names, trademarks, artwork and other intellectual property belong to their respective rights holders.

Marketplace pricing information is attributed to its respective provider.

Repository software licenses do not automatically grant rights to underlying third-party intellectual property.

## 12. Governance Decision Register

| Governance Question | Decision |
|---|---|
| PokéAPI metadata integration | Selected with attribution and applicable license compliance |
| TCGdex metadata integration | Selected with attribution and applicable license compliance |
| TCGplayer bulk pricing integration | Not selected |
| Cardmarket pricing through TCGdex API | Replaced by direct official exports |
| Cardmarket direct data integration | Selected based on official public data access and reuse announcements |
| Paid pricing APIs | Excluded |
| Raw marketplace dataset redistribution | Excluded by project policy |
| Copyrighted artwork redistribution | Excluded by default |
| Cross-currency pricing comparisons | Excluded |
| Aggregate pricing insights | Intended for publication subject to final review |
| Embedded Power BI data distribution | Pending publication review |

## 13. Outstanding Governance and Methodology Questions

- Confirm detailed definitions and calculation conventions for Cardmarket pricing metrics.
- Review applicable source terms immediately before public release.
- Review final aggregate pricing visualizations for publication suitability.
- Review embedded third-party data in Power BI files before distribution.
- Reassess usage permissions if additional marketplaces or automated pricing refreshes are introduced.

TCGplayer downstream usage questions are no longer blockers for the current project because TCGplayer pricing is not included in the final analytical dataset.

This document records project governance decisions and methodological safeguards. It is not a legal determination of data usage rights.