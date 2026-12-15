# Project title

> **Template instructions:** replace everything in _italics_, then delete this box.

_One or two sentences: what question is this project doing?_

## Data

Data and analysis outputs are **not** stored in this repository (see `.gitignore`).

| Dataset | Where it comes from | Where to put it |
| --- | --- | --- |
| _e.g., measurements.csv_ | _e.g., downloaded by `scripts/01_download_data.R` / EPA AQS, accessed 2026-10-01 / shared drive path_ | `data/raw/` |

## How to reproduce the results

Open `project.Rproj` in RStudio, then run everything in order:

```r
source("run_all.R")
```

| Script | Reads | Writes |
| --- | --- | --- |
| `scripts/01_download_data.R` | _source_ | `data/raw/` |
| `scripts/02_clean_data.R` | `data/raw/` | `data/clean/` |
| `scripts/03_analysis.R` | `data/clean/` | `output/` |
| `scripts/04_figures_tables.R` | `data/clean/`, `output/` | `figures/` |

## Folder structure

```
scripts/      all code, numbered in run order; folder paths are set in scripts/paths.R
data/raw/     original inputs, never edited by hand (not in git)
data/clean/   analysis-ready data made by scripts (not in git)
output/       analysis results, especially slow-to-re-run ones (not in git)
figures/      figures and tables for the manuscript
manuscript/   writing and presentations
scratch/      things you're testing that might not be used
```

## Software

_e.g., R 4.4; packages: tidyverse, sf, ..._

## 02_clean_data

02_clean_data_pipedwater.R

2010 IBGE piped water data from the Harmonized geospatial dataset from the 2010 Brazilian Demographic Census by IBGE.

Restricted to setor_code, V002 (permanent private dwellings), and V012 (permanent private dwellings supplied by general water network). An additional piped water percentage column is calculated as (V012/V002)*100.

6200 suppressed V012 observations, initially coded as -1, were changed to NA. 754 tracts had 0 permanent private dwellings.

Variable overview 
```
municipio_code             original 7-digit IBGE municipality code
CD_GEOCMU                  6-digit municipality code; join key to match w/ admin-2 shapefile
n_census_tracts            total census tracts in the municipality
n_valid_tracts             census tracts with valid piped-water data
total_dwellings            total permanent private dwellings across all tracts
valid_dwellings            dwellings in tracts with valid piped-water data
piped_water_dwellings      dwellings connected to the general water network in valid tracts
piped_water_pct            percentage of dwellings connected to the general water network
data_completeness_pct      percentage of dwellings represented by valid piped-water data
n_missing_V002             number of census tracts with missing total-dwelling counts
```
