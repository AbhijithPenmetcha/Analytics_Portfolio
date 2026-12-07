# Pokéfolio — Power BI Semantic Model

## 1. Overview

Pokéfolio: Pokémon TCG Product Strategy & Pricing Analytics uses Power BI as its business intelligence and analytical presentation layer, supported by a PostgreSQL relational database and materialized analytical views.

The semantic model separates catalogue metadata, character representation, creative contributions, variant documentation and secondary-market pricing into distinct analytical entities.

The architecture is designed to support reproducible analysis, consistent metric definitions and interactive business intelligence reporting.

## 2. Technical Architecture

**Data flow**

Source data → Python extraction and transformation → PostgreSQL relational tables → Analytical SQL views → Materialized dashboard views → Power Query → Power BI semantic model → DAX measures → Interactive reports

Power BI connects to PostgreSQL using Import mode. Materialized views provide precomputed analytical datasets, reducing the need to execute complex relational transformations during report interactions.

## 3. Imported Analytical Tables

| Power BI Table | PostgreSQL Materialized View | Records |
|---|---|---:|
| Card Portfolio | dashboard.mv_card_portfolio | 23,919 |
| Expansion Portfolio | dashboard.mv_expansion_portfolio | 221 |
| Character Relationships | dashboard.mv_character_relationships | 20,286 |
| Pokémon Representation | dashboard.mv_pokemon_representation | 1,025 |
| Illustrator Portfolio | dashboard.mv_illustrator_portfolio | 619 |
| Variant Portfolio | dashboard.mv_variant_portfolio | 30,957 |
| Marketplace Pricing | dashboard.mv_marketplace_pricing | 18,398 |
| Card Pricing | dashboard.mv_card_pricing | 21,439 |
| **Total** | **8 materialized views** | **116,864** |

The imported row count represents analytical records across different table grains, not unique cards.

The foundational model includes two additional reporting tables:

- Calendar: 11,323 continuous daily dates.
- _Measures: Centralized DAX measure library with a hidden placeholder column.

The final report also imports Character Opportunities using `sql/views/04_create_character_opportunities.sql`. Its records are excluded from the eight-view total above.

## 4. Semantic Model Relationships

The model uses active, single-direction relationships to maintain predictable filter propagation and prevent ambiguous analytical paths.

| Parent Table | Related Table | Relationship Key |
|---|---|---|
| Calendar | Expansion Portfolio | Date / release_date |
| Expansion Portfolio | Card Portfolio | set_id |
| Card Portfolio | Character Relationships | card_id |
| Pokémon Representation | Character Relationships | pokemon_id |
| Card Portfolio | Variant Portfolio | card_id |
| Card Portfolio | Marketplace Pricing | card_id |
| Card Portfolio | Card Pricing | card_id |

The seven foundational relationships are configured as one-to-many with single-direction filtering.

The Card Pricing relationship intentionally preserves the complete card catalogue while allowing physical pricing records to be filtered through Card Portfolio.

Illustrator Portfolio remains disconnected because it contains preaggregated illustrator-format records. Date-sensitive illustrator analysis should instead use the detailed Card Portfolio table.

## 5. Calendar Dimension

A dedicated Calendar table supports chronological reporting and time-intelligence calculations.

Calendar attributes include:

- Year, quarter and month
- Chronological month and quarter sorting
- Year-month and year-quarter labels
- Completed-year indicator

Automatic date/time tables are disabled.

Historical analyses use the release-date quality indicator to exclude unreliable catalogue dates. The incomplete 2026 reporting year is excluded from selected completed-year growth calculations.

## 6. DAX Measure Library

The baseline semantic model contains 66 foundational DAX measures organized into five analytical display folders.

| Display Folder | Measures |
|---|---:|
| 01 - Executive Overview | 8 |
| 02 - Product Strategy | 10 |
| 03 - Character Intelligence | 12 |
| 04 - Creative & Promotional Strategy | 13 |
| 05 - Pricing Intelligence | 23 |
| **Total** | **66** |

The measure library supports:

- Catalogue scale and physical versus digital composition
- Expansion size, historical growth and rolling averages
- Pokémon representation, fractional attribution and assortment gaps
- Illustrator contributions, promotional collections and variant coverage
- Pricing coverage, valuation benchmarks, premium tiers and pricing signals

Tabular Model Definition Language (TMDL) is used to organize measure display folders and maintain consistent formatting conventions.

## 7. Report Design System

The report uses a custom visual identity named **The Indigo League**.

### Color Palette

| Color | Hex Code | Application |
|---|---|---|
| Deep Indigo | #202B46 | Branding and primary emphasis |
| Steel Blue | #526C91 | Primary analytical visuals |
| Muted Crimson | #B85C65 | Negative signals and contrast |
| Champagne | #C1A36B | Decorative accents |
| Sage Green | #71988A | Supporting analytical categories |
| Muted Violet | #8576A5 | Supporting analytical categories |
| Porcelain | #F3F5F9 | Report canvas |
| White | #FFFFFF | Visual backgrounds |

### Layout Standards

- Custom 1600 × 900 pixel canvas
- 16:9 aspect ratio
- Segoe UI typography
- Square-edged visual containers as the intended design standard
- Minimal borders and decorative shadows
- Consistent branded header; source attribution is provided in repository documentation
- Interactive page navigation
- Reusable report page framework

## 8. Report Structure

| Page | Report Title | Analytical Focus |
|---|---|---|
| 01 | The Big Picture | Executive Overview |
| 02 | The Evolution | Product Strategy |
| 03 | Beyond the Pokédex | Character Intelligence |
| 04 | The Art of the Game | Creative & Promotional Strategy |
| 05 | The Price of Power | Pricing Intelligence |

The completed report contains 20 analytical visuals and 25 KPI cards. Selective cross-filtering connects product series to card category mix on page 1, product series to release history on page 2, and rarity to the pricing watchlist on page 5. Portfolio KPI cards remain static during these interactions.

## 9. Model Validation

Final regression testing was performed after DAX measure creation, TMDL organization and report framework development.

| Analytical Area | Tests | Passed |
|---|---:|---:|
| Executive Overview | 6 | 6 |
| Product Strategy | 2 | 2 |
| Character Intelligence | 4 | 4 |
| Creative & Promotional Strategy | 5 | 5 |
| Pricing Intelligence | 10 | 10 |
| **Total** | **27** | **27** |

All 27 tested measures matched their established expected values.

### Selected Reconciliation Results

| Metric | Validated Result |
|---|---:|
| Total catalogue cards | 23,919 |
| Physical cards | 21,439 |
| Digital cards | 2,480 |
| Total expansions and sets | 221 |
| Total series | 21 |
| Pokémon species | 1,025 |
| Digitally represented species | 856 |
| Digital assortment gap | 169 |
| Mapped Pokémon card appearances | 20,140 |
| Distinct illustrator labels | 415 |
| Cards with illustrator attribution | 23,207 |
| Documented variants | 30,957 |
| Cards with variant documentation | 16,669 |
| Cards with validated marketplace pricing | 17,696 |
| Validated marketplace products | 18,398 |
| Eligible pricing signal products | 4,192 |

## 10. Analytical Guardrails

- Card counts represent catalogue records, not units sold or production volumes.
- Character representation uses fractional attribution to avoid double-counting cards featuring multiple Pokémon.
- Digital assortment gaps represent absence within the captured dataset, not confirmed commercial demand or definitive absence from the game.
- Illustrator counts represent distinct source labels rather than independently verified individual artists.
- Variant documentation coverage reflects source completeness rather than the actual availability of card variants.
- Cardmarket pricing represents secondary-market benchmarks, not official retail prices, revenue or realized sales.
- Pricing coverage uses the physical catalogue as its denominator.
- Short-window pricing signals compare available marketplace averages and do not constitute a historical price time series or forecast.
- Snapshot-level aggregate tables must not be interpreted as dynamically date-filtered detailed records.
- Cross-format assortment measures require appropriate filter context. Single-format slicers can distort cross-format comparisons unless their interactions are controlled.
- Final regression testing confirms selected baseline values; it does not exhaustively validate every measure under every possible filter combination.

## 11. Power BI Project Files

| File | Purpose |
|---|---|
| powerbi/Pokefolio.pbix | Power BI report and imported semantic model |
| powerbi/model/Pokefolio_Measures.tmdl | Measure definitions and organization |
| powerbi/theme/Pokefolio_Theme.json | Custom Indigo League report theme |

The PBIX is retained locally and excluded from public distribution. The TMDL captures the baseline measure library, not the complete final semantic model; later page-specific measures, calculated columns and supplementary relationship configuration are not fully represented. The JSON provides the report theme. Static report previews are stored in `assets/dashboard/`.

## 12. Development Status

The five-page report is complete, with selected metric reconciliation and three tested visual interactions. The 27 baseline regression tests do not constitute exhaustive testing of all final filter contexts.

**Model validation status:** 27 of 27 final regression tests passed.

**Software and data acquisition expenditure:** $0.