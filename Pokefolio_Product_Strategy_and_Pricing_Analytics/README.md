# Pokéfolio.
### Exploring the business behind the cards.

**Gotta analyze ’em all.**

23,919 cards. 1,025 Pokémon. 40 SQL analyses. One question: **What can the Pokémon Trading Card Game teach us about product strategy?**

Pokéfolio transforms fragmented public datasets into an end-to-end business intelligence solution, exploring product release strategy, character assortment, creative differentiation and secondary-market pricing across physical and digital Pokémon TCG portfolios.

`PostgreSQL` · `Advanced SQL` · `Python` · `Power BI` · `DAX` · `Business Strategy`

![Pokéfolio Executive Overview](assets/dashboard/01_the_big_picture.png)

## By the Numbers

| Catalogue | Data Engineering | Business Intelligence |
|:---|:---|:---|
| 23,919 trading cards | 325,982 relational records | 40 SQL analyses |
| 221 sets and expansions | 12 relational tables | 5 interactive report pages |
| 1,025 Pokémon species | 8 materialized views | 25 KPI cards |
| 17,696 validated priced cards | 50/50 metadata validation checks | 20 analytical visuals |
| 82.54% physical pricing coverage | 3 integrated data sources | $0 data acquisition cost |

## What the Cards Revealed

| Finding | Strategic application |
|---|---|
| **14.80%** physical catalogue growth in 2025 | Release planning and assortment benchmarking |
| **169 Pokémon species** absent from the observed digital catalogue | Digital character assortment screening |
| **37.7% larger** average Scarlet & Violet set size versus Sword & Shield | Release frequency versus assortment depth |
| **97.61%** of digitally credited illustrator names also appear physically | Cross-format creative portfolio planning |
| **€0.59** median standard price, with approximately 78% of priced cards below €5 | Marketplace price segmentation |
| **39.10%** of eligible marketplace products exhibit material pricing-window differences | Exception-based marketplace monitoring |

One particularly interesting finding? **Tinkaton's relative catalogue representation is 4.35 times greater digitally than physically.** Character positioning isn't necessarily the same across formats.

[Explore the complete business findings](docs/BUSINESS_INSIGHTS.md) · [Read the strategic recommendations](docs/STRATEGIC_RECOMMENDATIONS.md)

## Explore the Dashboard

Five perspectives. One integrated analytical framework.

| Report page | Business focus |
|---|---|
| [01 — The Big Picture](assets/dashboard/01_the_big_picture.png) | Executive portfolio overview |
| [02 — The Evolution](assets/dashboard/02_the_evolution.png) | Release cadence and product strategy |
| [03 — Beyond the Pokédex](assets/dashboard/03_beyond_the_pokedex.png) | Character representation and assortment opportunities |
| [04 — The Art of the Game](assets/dashboard/04_the_art_of_the_game.png) | Illustrators, promotions and variant strategy |
| [05 — The Price of Power](assets/dashboard/05_the_price_of_power.png) | Commercial pricing intelligence |

[![Product Strategy](assets/dashboard/02_the_evolution.png)](assets/dashboard/02_the_evolution.png)

[![Character Intelligence](assets/dashboard/03_beyond_the_pokedex.png)](assets/dashboard/03_beyond_the_pokedex.png)

[![Creative Strategy](assets/dashboard/04_the_art_of_the_game.png)](assets/dashboard/04_the_art_of_the_game.png)

[![Pricing Intelligence](assets/dashboard/05_the_price_of_power.png)](assets/dashboard/05_the_price_of_power.png)

## Under the Hood

**Public Data → Python ETL → PostgreSQL → Analytical Views → Materialized Views → Power BI → Strategic Recommendations**

| Capability | Implementation |
|---|---|
| Data engineering | API extraction, TypeScript parsing, transformation and transactional loading |
| Database design | Relational modelling, bridge tables, constraints and indexing |
| Advanced SQL | CTEs, window functions, rolling averages, percentile analysis, HHI, Gini coefficients and entropy |
| Decision modelling | Fractional attribution, representation indices, weighted opportunity scoring and sensitivity analysis |
| Pricing intelligence | Multi-source matching, coverage reconciliation, paired pricing benchmarks and exception detection |
| Business intelligence | DAX, dimensional modelling, interactive filtering and executive reporting |

## Repository Guide

| Directory | Contents |
|---|---|
| [src/](src/) | Python extraction, transformation and loading pipelines |
| [sql/schema/](sql/schema/) | Relational database architecture |
| [sql/analysis/](sql/analysis/) | Eight analytical modules containing 40 SQL analyses |
| [sql/views/](sql/views/) | Analytical and dashboard-ready views |
| [sql/validation/](sql/validation/) | Database integrity and reconciliation checks |
| [tests/](tests/) | Python data quality audits |
| [powerbi/](powerbi/) | Report theme and baseline DAX measure definitions |
| [docs/](docs/) | Business findings, methodology and strategic recommendations |

## Documentation

- [Executive Summary](docs/EXECUTIVE_SUMMARY.md)
- [Business Insights](docs/BUSINESS_INSIGHTS.md)
- [Strategic Recommendations](docs/STRATEGIC_RECOMMENDATIONS.md)
- [Data Quality and Methodology](docs/DATA_QUALITY_AND_METHODOLOGY.md)
- [Pricing Data Contract](docs/PRICING_DATA_CONTRACT.md)
- [Power BI Model](docs/POWER_BI_MODEL.md)
- [Data Sources and Governance](DATA_SOURCES.md)

## Data Sources & Limitations

Data sourced from [PokéAPI](https://pokeapi.co/), [TCGdex](https://tcgdex.dev/) and [Cardmarket](https://www.cardmarket.com/).

Marketplace pricing snapshot: December 5, 2026. All pricing is expressed in EUR.

Catalogue representation is not consumer demand. Secondary-market pricing is not company revenue. Opportunity scores support prioritization, not commercial forecasts.

Raw datasets, database backups and embedded Power BI datasets are excluded from public distribution. The repository provides the analytical code, documentation and static dashboard previews. Full clean-environment reconstruction has not been independently verified.

## About the Author

**Abhijith Penmetcha**

Business Analytics | Product Strategy | Commercial Intelligence | Supply Chain Analytics

[Explore my Analytics Portfolio](https://github.com/AbhijithPenmetcha/Analytics_Portfolio)

---

*Built with curiosity, SQL, and a lifelong appreciation for Pokémon.*

*Independent educational and professional portfolio project. Not affiliated with or endorsed by The Pokémon Company International or the respective data providers. Pokémon intellectual property belongs to its respective rights holders.*