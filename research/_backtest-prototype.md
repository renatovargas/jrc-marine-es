# Backtest of candidate backcast methods (prototype, December 2026)

These notes record why the experimental page uses the method it does. Every observed country-year
in the published panel was hidden in turn and re-estimated from that country's other years.

- **Two-sided**: donors may be earlier or later years.
- **One-sided**: donors are later years only. This reproduces the situation of the accession gaps, which
  are always at the start of a country's series.

The metrics are:

- **WAPE**: sum of |estimate - actual| over sum of actual. It is dominated by the large
  countries.
- **MdAPE**: median absolute percentage error. This is the typical country.

Country-years under 1,000 t or 0.5 million euro rent were excluded from the scoring.

## Tonnes

| Method | Two-sided WAPE | Two-sided MdAPE | One-sided WAPE | One-sided MdAPE |
|---|---|---|---|---|
| Naive: mean of 3 nearest years | 9.0% | 6.6% | 11.4% | 8.8% |
| Ratio to Eurostat catch, by FAO area group, 3 donors | 4.7% | 2.1% | 8.2% | 2.6% |
| **Ratio to Eurostat catch, country total, 3 donors** | **4.7%** | **2.2%** | **6.3%** | **2.7%** |
| Same, 1 donor | 4.9% | 1.9% | 5.7% | 2.1% |
| Same, 5 donors | 5.3% | 2.2% | 6.9% | 2.9% |

Choice: country total with 3 donors. The area-group ratio is unstable when a donor area is tiny;
Poland outside area 27 sent one estimate to eight times the actual. One donor scores marginally
better but is fragile to a single odd year.

Bug found on the way: Eurostat has holes (Ireland, area 27, 2018 to 2021). The ratio must use only
donor years where both the panel and the indicator are present. Counting an indicator hole as zero
inflated the Irish ratio three times.

## Resource rent (nominal euro, using the chosen tonnes)

| Method | Two-sided WAPE | One-sided WAPE, same regime | One-sided WAPE, cross regime |
|---|---|---|---|
| Box 2 passes 2 and 3 (other countries' species prices) | 84% | 91% | n/a |
| Box 2 times a country factor from donor years | 43% | 50% | n/a |
| Box 2 adjusted by an EU year index | 37% | 42% | n/a |
| Naive: mean constant-euro rent of 3 donors, reinflated | 30.2% | 32.5% | 57% |
| **Own unit rent (constant euro / kg, by species and sea) x estimated tonnes** | **29.7%** | **32.0%** | **53%** |

(The Box 2 rows were scored with an earlier tonnes estimate that had the Ireland bug; the ranking
does not depend on it.)

Choice: own unit rent. It is at least as accurate as the naive carry, responds to the estimated
tonnage, and gives species by sub-region detail for the SUTs. Box 2 with other countries' prices is
poor at country level because profitability is country-specific; Box 2 was designed for a few
fleets inside an otherwise observed country.

About 30% error on rent is close to the year-to-year noise of fleet profitability itself. No
candidate beat it. This is why the page publishes empirical intervals.

## Cross-regime cases

When the target year is 2002-2007 (DCF 2011 call) but the donors are STECF years, the errors
grow: tonnes WAPE 28%, MdAPE 11%; rent WAPE 53%. Only 18 to 19 test cases exist, Spain 2007 being
the worst, because DCF coverage of Spain is a third of STECF's. HRV 2002-2007, BGR 2002-2006 and
ROU 2002-2007 are in this situation.
