# Backcasting missing country-years: literature and method choice

Working notes for the experimental backcast page
(`documentation/methods/experimental-backcast/index.qmd`). The underscore keeps Quarto from
rendering this file. Source PDFs are in `reference/backcasting/` (gitignored).

## The gap

The published panel (`data/outputs/results/fish_provisioning.RDS`, 2002 to 2023) has no records
for 48 country-years. The usual explanation is EU accession, which covers most of them
but not all:

| Group | Country-years | Reason |
|---|---|---|
| 2004 enlargement | CYP, EST, MLT 2002-2004; LTU, POL 2002-2003; SVN 2002-2005 | Not yet in the DCF data call. |
| 2007 enlargement | BGR 2002-2006; ROU 2002-2007 | Same. BGR 2007 and ROU 2008-2010 report almost nothing. |
| 2013 enlargement | HRV 2002-2011 | Croatia enters STECF in 2012. |
| Member, not reported | GRC 2002 and 2007-2013 | Greece was a member throughout. Largest gap in value. |
| Member, not reported | IRL 2002, PRT 2002 | One year each. |

## Sources read

**UNSD (2018), Handbook on Backcasting, draft for the AEG on National Accounts**
(`un_aeg_2018_backcasting.pdf`). The most useful general frame. It classifies methods as follows:

- *Retrapolation*: link at an overlap year with a ratio, then carry the series back on the old
  series' growth. Assumes the discrepancy persists in constant proportion. The handbook calls this
  a strong assumption.
- *Interpolation* and *mixed splicing*: for when the discrepancy grows over time, or when
  auxiliary information can pin intermediate points.
- *Modelled data* (Chow-Lin type): a parametric relationship between the target and a related
  indicator, estimated where both exist and applied to the back period. It assumes the
  relationship is stable. The handbook says to test that stability when the overlap is long
  enough.
- *Quality ranking*: direct data is high quality, transformed administrative data is medium, and
  related indicators or pure splicing are low. Fixed ratios should be used only when nothing
  corroborates, and should be monitored.
- *Validation*: back-estimates must be checked against independent sources.

**Tyndall (2014), ABS, Backcasting, bridging, parallel runs** (`un_aeg_2014_backcasting_abs.pdf`).
The ABS splices back with historic series, or with an indicator series, using bridging factors.
Splicing works best at the lowest level of aggregation available.

**Eurostat (2018), ESS guidelines on temporal disaggregation, benchmarking and reconciliation**
(`eurostat_2018_temporal_disaggregation.pdf`, DOI 10.2785/743998). This is the ESS-endorsed
family of benchmark-to-indicator methods: pro-rata, Denton and Chow-Lin. Its recommendation is to
use a related indicator whenever one exists rather than a purely mechanical method, and to choose
the simplest method the data support. The guideline is written for frequency conversion; the
same benchmark-to-indicator logic applies to extending a series backwards.

**Chow and Lin (1971)** (not downloaded; standard reference). The best linear unbiased estimator
of a target series from a related series. The ratio estimator is its special case with no
intercept and errors proportional to the indicator.

**Cochran (1977), Sampling Techniques, ch. 6** (not downloaded). The ratio estimator
`Y_hat = (sum y / sum x) * X`. It is efficient when y is roughly proportional to x through the
origin, which is the case for a fleet subset of national catch.

**Honaker and King (2010), What to do about missing values in time-series cross-section data**,
AJPS 54(2) 561-581 (`honaker_king_2010_amelia.pdf`). This is the Amelia II multiple-imputation
model for panels: smooth time trends, unit fixed effects, lags and leads, and priors on
individual cells. It is the standard statistical alternative. It was rejected here for three
reasons:

1. It imputes the aggregate cell only. The accounts need species by sub-region records so the SUTs
   can be built, and Amelia has no mechanism to produce that structure.
2. It assumes data are missing at random given the observed covariates. Accession gaps are
   structural (the country was outside the data call), so the imputation leans entirely on
   extrapolating time trends at the series edge. That is where such models are weakest.
3. With 22 countries and about 20 years, and resource rent that moves by 30% a year, the
   imputation variance would be very wide. It would add no information beyond what the
   related-indicator approach already uses.

The paper is still worth citing as the reason a model-based option was considered and set aside.

**Sea Around Us catch reconstruction** (Zeller and Pauly; `zeller_pauly_catch_reconstruction_methods.pdf`,
`pew_sau_2015_catch_reconstruction.pdf`). The fisheries-specific precedent. It fills missing
national catch with "anchor points": an independent estimate for a year, expanded to country
level, with interpolation between anchors. Here, Eurostat catches play the anchor role for every
missing year. The reconstruction literature also notes that official FAO/Eurostat catch is a
lower bound for some sectors. That matters less here because only the *ratio* between STECF landings and the official
catch enters the estimate.

**Eurostat fish_ca metadata** (`eurostat_fish_ca_esms.htm`). Catches are in tonnes live weight
from 2000 onward, by species and FAO major area. Each EU and EEA country reports the nominal catch
of vessels flying its flag. Candidate countries (HR, BG, RO before accession) are included.
`fish_ca_main` covers FAO areas 21, 27, 34, 37, 41, 47 and 51. The area "0" total is unreliable
(Greece 2018 is 0), so the lookup rebuilds the total from the areas.

## Decision

The related indicator exists for every missing country-year: Eurostat catches by flag country.
The UN and ESS guidance both say to use it instead of extrapolating. Rent has no independent
indicator, so it is decomposed as tonnes times unit rent. The country's own unit rent from the
nearest observed years is used. This is Box 2 pass 1 (country average price) borrowed across
time instead of across fleets.

Every choice was tested by a leave-one-year-out backtest on the 427 observed country-years (see
`_backtest-prototype.md`). The backtest also gives the empirical 80% intervals published with
the estimates.

## Points to report

- The 2007/2008 source break (DCF 2011 call to STECF 2025) is a level break in coverage. Spain's
  2002-2007 tonnage is about a third of its STECF level. The backcast does not fix that; it is a
  different problem. The same ratio machinery could produce a coverage-adjusted
  2002-2007 series later.
- HRV, BGR and ROU in 2002-2007 have no DCF-era years to borrow from, so their ratio and unit rent
  come from STECF years. The backtest shows these cross-regime estimates are much less accurate.
  The page reports separate intervals for them.
