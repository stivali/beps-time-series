# BEPS Time Series

## Overview

This repository contains an R script for constructing monthly time series of Brazilian social security benefits using the Excel files of the *Boletim Estatístico da Previdência Social* (BEPS — Statistical Bulletin of Social Security), published by the Brazilian Ministry of Social Security.

The BEPS provides detailed information on social security benefits, including statistics that are not readily available from other public sources or are not available at the same frequency.

The main purpose of this repository is to facilitate the extraction and harmonization of these statistics across bulletin editions, accounting for changes in file structure, worksheet identifiers and table layouts over time.

## Data sources

The original Excel files are publicly available from the Brazilian Ministry of Social Security:

- [BEPS — Historical editions](https://www.gov.br/previdencia/pt-br/assuntos/previdencia-social/Dados-estatisticos-previdencia-social-e-inss/boletins-da-previdencia-social/BEPS-anteriores)

Additional social security statistics are available through:

- [AEPS Infologo](https://www3.dataprev.gov.br/infologo/inicio.htm)

The original Excel files are not included in this repository. They must be downloaded manually and organized according to the directory structure documented in data/file_structure.txt.

Some original filenames were manually adjusted to ensure chronological ordering and compatibility with the processing script.

## Application

The current application extracts information for three benefit categories:

- Regular sickness benefit (*Auxílio-Doença Previdenciário*).
- Work-related sickness benefit (*Auxílio-Doença Acidentário*).
- Prisoners' dependants benefit (*Auxílio-Reclusão*).

For each benefit category, the script extracts information on:

- Newly granted benefits (*benefícios concedidos*).
- Benefits issued for payment (*benefícios emitidos*).
- Terminated benefits (*benefícios cessados*).

The dataset includes both benefit counts and monetary values, disaggregated by urban and rural categories.

## Temporal coverage

| Benefit category | Granted and issued | Terminated |
|---|---|---|
| Regular sickness benefit | Jan. 2004 – Sep. 2026 | Dec. 2007 – Aug. 2026 |
| Work-related sickness benefit | Jan. 2004 – Sep. 2026 | Dec. 2007 – Aug. 2026 |
| Prisoners' dependants benefit | Jul. 2005 – Sep. 2026 | Dec. 2007 – Aug. 2026 |

These intervals represent the intended coverage of the extraction procedure. Individual observations may be missing in the original publications.

## Processing methodology

The structure of the BEPS Excel files has changed over time. Earlier editions often contain separate Excel files for individual tables, whereas more recent editions contain multiple worksheets in a single workbook.

The script accounts for these differences through period-specific extraction procedures.

For editions published from January 2008 onwards, the following worksheet identifiers are used:

| Administrative movement | 2008–2018 | 2019–2026 |
|---|---|---|
| Granted benefits | 03 | 04 |
| Issued benefits | 11 | 15 |
| Terminated benefits | 17 | 21 |

The extraction of individual benefit categories depends on three elements:

- The relevant worksheet.
- The cell range containing the desired statistics.
- The benefit category labels used in the original tables.

The current script can therefore serve as a starting point for constructing time series for other social security benefits, provided that these elements are appropriately adjusted.

The script assigns reference months based on the chronological ordering of the input files. Missing, duplicated or incorrectly ordered files may affect the extraction results.

## Data limitations

### Reference periods

The reference month for granted and issued benefits corresponds to the month of the bulletin edition. For terminated benefits, the reference month corresponds to the preceding month in the editions processed by this script.

### Terminated sickness benefits

Particular caution is required when interpreting the historical series of terminated sickness benefits.

A benefit may be terminated, subsequently reactivated, and terminated again. Since reactivations are not separately identified in the published statistics used here, the same benefit may be counted as terminated more than once over a given period.

Consequently, summing monthly terminations may overestimate the number of distinct benefits effectively terminated during the year.

Furthermore, changes in the number of issued benefits cannot necessarily be reconciled with the difference between newly granted and terminated benefits.

The termination series is retained for completeness, but its use as a measure of definitive benefit exits or for stock-flow reconciliation is not recommended.

## Requirements

The script is written in R and require the following packages:

- `readxl`
- `tidyverse`

## Usage

The repository provides both the processed dataset and the R script used to construct it.

To reproduce the dataset:

1. Download the original BEPS Excel files.
2. Organize the files according to the directory structure documented in `data/file_structure.txt`.
3. Open the `beps-time-series.Rproj` project in RStudio.
4. Adjust the input file paths in `beps-time-series.R` to match your local data directory.
5. Run `beps-time-series.R` to construct the harmonized dataset and generate the figures.

The script uses absolute paths for the original Excel files and relative paths for the generated dataset and figures.

## Output

The processed dataset is available in `data/beps_ad_ar.RDS` and can be loaded directly into R:

```r
beps_ad_ar <- readRDS("data/beps_ad_ar.RDS")
```

The dataset contains monthly observations by benefit category and administrative movement.

| Variable | Description |
|---|---|
| `competencia` | Reference month |
| `especie` | Benefit category |
| `tipo` | Administrative movement |
| `qnt_total` | Total number of benefits |
| `qnt_urbana` | Number of urban benefits |
| `qnt_rural` | Number of rural benefits |
| `valor_total` | Total monetary value |
| `valor_urbana` | Monetary value of urban benefits |
| `valor_rural` | Monetary value of rural benefits |
| `arquivo` | Source Excel file |

Variable names and benefit labels are retained in Portuguese to facilitate comparison with the original publications.

Monetary values are retained as reported in the original BEPS tables, without adjustment for inflation. Users should consult the original publications to verify the reporting units.

The `figures` directory contains graphical representations of the time series for the three benefit categories.

## Example

Monthly series of regular sickness benefits:

![Regular sickness benefits](figures/ad_previdenciario_2004_2026.png)

## Disclaimer

This is an independent data processing project and is not an official product of the Brazilian Ministry of Social Security, INSS, or Ipea.

Users should consult the original publications and assess the suitability of the extracted statistics for their specific research purposes.

## Author

Matheus Stivali